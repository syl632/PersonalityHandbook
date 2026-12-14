import { common } from '@kit.AbilityKit';
import { display } from '@kit.ArkUI';
import { camera } from '@kit.CameraKit';

interface CameraRequest {
  resolve: (photo: camera.Photo) => void;
  reject: (error: Error) => void;
  timeout: number;
}

export class CheckInCameraSession {
  private input?: camera.CameraInput;
  private preview?: camera.PreviewOutput;
  private output?: camera.PhotoOutput;
  private session?: camera.PhotoSession;
  private capture?: CameraRequest;
  private previewAspect: number = 4 / 3;

  async start(context: common.UIAbilityContext, surfaceId: string): Promise<number> {
    const manager = camera.getCameraManager(context);
    const cameras = manager.getSupportedCameras();
    const device = cameras.find(item => item.cameraPosition === camera.CameraPosition.CAMERA_POSITION_BACK) ?? cameras[0];
    if (!device || manager.isCameraMuted()) throw new Error('Camera unavailable');

    const mode = camera.SceneMode.NORMAL_PHOTO;
    const capability = manager.getSupportedOutputCapability(device, mode);
    const previewProfile = capability.previewProfiles.find(profile =>
      profile.format === camera.CameraFormat.CAMERA_FORMAT_RGBA_8888 &&
      profile.size.width === 1280 && profile.size.height === 720) ??
      capability.previewProfiles.find(profile => profile.size.width === 1280 && profile.size.height === 960) ??
      capability.previewProfiles[0];
    const photos = capability.photoProfiles.filter(profile => profile.format === camera.CameraFormat.CAMERA_FORMAT_JPEG);
    if (!previewProfile || photos.length === 0) throw new Error('Camera profiles unavailable');

    const size = previewProfile.size;
    this.previewAspect = size.width / size.height;
    const photoProfile = photos.find(profile => profile.size.width === size.width && profile.size.height === size.height) ??
      photos.find(profile => profile.size.width * size.height === profile.size.height * size.width) ?? photos[0];

    const input = manager.createCameraInput(device);
    this.input = input;
    await input.open();
    const preview = manager.createPreviewOutput(previewProfile, surfaceId);
    this.preview = preview;
    const output = manager.createPhotoOutput(photoProfile);
    this.output = output;
    output.on('photoAvailable', (error, photo) => {
      const request = this.output === output ? this.finishCapture() : undefined;
      if (request && photo && (!error || error.code === 0)) {
        request.resolve(photo);
      } else {
        request?.reject(new Error('Camera returned no photo'));
        if (photo) this.release(() => photo.release());
      }
    });

    const session = manager.createSession<camera.PhotoSession>(mode);
    this.session = session;
    session.beginConfig();
    session.addInput(input);
    session.addOutput(preview);
    session.addOutput(output);
    await session.commitConfig();
    await session.start();
    return this.rotatePreview();
  }

  rotatePreview(): number {
    const preview = this.preview;
    if (!preview) return 1 / this.previewAspect;
    try {
      const rotation = preview.getPreviewRotation(display.getDefaultDisplaySync().rotation * 90);
      preview.setPreviewRotation(rotation);
      return rotation === camera.ImageRotation.ROTATION_90 || rotation === camera.ImageRotation.ROTATION_270
        ? 1 / this.previewAspect : this.previewAspect;
    } catch {
      return 1 / this.previewAspect;
    }
  }

  async takePhoto(): Promise<camera.Photo> {
    const output = this.output;
    if (!output || this.capture) throw new Error('Camera not ready');
    const settings: camera.PhotoCaptureSetting = { quality: camera.QualityLevel.QUALITY_LEVEL_HIGH };
    try {
      settings.rotation = output.getPhotoRotation(display.getDefaultDisplaySync().rotation * 90);
    } catch {
      // The camera still supports capture if the current display rotation is unavailable.
    }
    return new Promise<camera.Photo>((resolve, reject) => {
      const timeout = setTimeout(() => { this.cancelCapture(); }, 8000);
      const request: CameraRequest = { resolve: resolve, reject: reject, timeout: timeout };
      this.capture = request;
      const onError = (): void => {
        if (this.capture === request) this.cancelCapture();
      };
      try {
        output.capture(settings).catch(onError);
      } catch {
        onError();
      }
    });
  }

  async stop(): Promise<void> {
    this.cancelCapture();
    const session = this.session;
    const input = this.input;
    const preview = this.preview;
    const output = this.output;
    this.session = undefined;
    this.input = undefined;
    this.preview = undefined;
    this.output = undefined;
    await this.release(() => session?.stop());
    await this.release(() => input?.close());
    await this.release(() => preview?.release());
    await this.release(() => output?.release());
    await this.release(() => session?.release());
  }

  private finishCapture(): CameraRequest | undefined {
    const request = this.capture;
    if (request) clearTimeout(request.timeout);
    this.capture = undefined;
    return request;
  }

  private cancelCapture(): void {
    this.finishCapture()?.reject(new Error('Camera capture interrupted'));
  }

  private async release(action: () => Promise<void> | undefined): Promise<void> {
    try {
      await action();
    } catch {
      // Continue releasing the other camera resources after a device error.
    }
  }
}
