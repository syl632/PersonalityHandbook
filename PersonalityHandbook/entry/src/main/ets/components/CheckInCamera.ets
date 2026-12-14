import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';
import { image } from '@kit.ImageKit';
import { CheckInPhotos } from '../data/CheckInPhotos';
import { CheckInCameraSession } from '../data/CheckInCameraSession';
import { PersonaGroup } from '../model/Handbook';
import { INK, MUTED, PAPER, PERSONA_COLORS, RULE } from '../theme/Palette';

const CAMERA_PERMISSION: Permissions = 'ohos.permission.CAMERA';

@Component
export struct CheckInCamera {
  photos?: CheckInPhotos;
  @Prop @Watch('onVisibilityChanged') foreground: boolean = true;
  @Prop group: PersonaGroup = PersonaGroup.Green;
  onSelected: (name: string) => void = () => {};
  @State ready: boolean = false;
  @State busy: boolean = false;
  @State previewMessage: string = '正在打开相机…';
  @State feedback: string = '';
  @State viewportWidth: number = 0;
  @State viewportHeight: number = 0;
  @State previewAspect: number = 3 / 4;
  private mounted: boolean = false;
  private exiting: boolean = false;
  private requestedPermission: boolean = false;
  private surfaceId: string = '';
  private surface: XComponentController = new XComponentController();
  private camera: CheckInCameraSession = new CheckInCameraSession();
  private cameraWork: Promise<void> = Promise.resolve();

  aboutToAppear(): void {
    this.mounted = true;
  }

  aboutToDisappear(): void {
    this.mounted = false;
    this.stopPreview();
  }

  private onVisibilityChanged(): void {
    if (this.foreground) {
      this.startPreview();
    } else {
      this.stopPreview();
    }
  }

  private startPreview(): void {
    this.cameraWork = this.cameraWork.then(async () => {
      if (!this.mounted || !this.foreground || this.exiting || this.busy || this.ready || this.surfaceId === '') return;
      this.previewMessage = '正在打开相机…';
      try {
        const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
        const manager = abilityAccessCtrl.createAtManager();
        const token = context.applicationInfo.accessTokenId;
        let granted = manager.checkAccessTokenSync(token, CAMERA_PERMISSION) === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
        if (!granted && !this.requestedPermission) {
          this.requestedPermission = true;
          const result = await manager.requestPermissionsFromUser(context, [CAMERA_PERMISSION]);
          granted = result.authResults[0] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
        }
        if (!this.mounted || !this.foreground || this.busy || this.surfaceId === '') return;
        if (!granted) {
          this.previewMessage = '相机权限未开启';
          return;
        }
        this.previewAspect = await this.camera.start(context, this.surfaceId);
        this.ready = this.mounted && this.foreground && !this.busy;
      } catch {
        await this.camera.stop();
        this.previewMessage = '相机暂时无法使用';
      }
    });
  }

  private stopPreview(): Promise<void> {
    this.ready = false;
    this.cameraWork = this.cameraWork.then(() => {
      this.ready = false;
      return this.camera.stop();
    });
    return this.cameraWork;
  }

  private async takePhoto(): Promise<void> {
    const photos = this.photos;
    if (!photos || !this.ready || this.busy) return;
    this.busy = true;
    this.feedback = '';
    try {
      const photo = await this.camera.takePhoto();
      let name: string;
      try {
        const jpeg = await photo.main.getComponent(image.ComponentType.JPEG);
        name = await photos.stageCapture(jpeg.byteBuffer);
      } finally {
        await photo.release().catch(() => {});
      }
      await this.deliver(photos, name);
    } catch {
      await this.stopPreview();
      this.feedback = '拍照失败，请重试。';
    } finally {
      this.busy = false;
      this.startPreview();
    }
  }

  private async pickFromAlbum(): Promise<void> {
    const photos = this.photos;
    if (!photos || this.busy) return;
    this.busy = true;
    this.feedback = '';
    try {
      await this.stopPreview();
      if (!this.mounted) return;
      const name = await photos.pick();
      if (name !== '') await this.deliver(photos, name);
    } catch {
      this.feedback = '无法添加这张照片，请重试。';
    } finally {
      this.busy = false;
      this.startPreview();
    }
  }

  private async deliver(photos: CheckInPhotos, name: string): Promise<void> {
    if (!this.mounted) {
      await photos.discard(name, true);
      return;
    }
    this.exiting = true;
    this.onSelected(name);
  }

  private previewWidth(): number | string {
    if (this.viewportWidth <= 0 || this.viewportHeight <= 0) return '100%';
    return Math.min(this.viewportWidth, this.viewportHeight * this.previewAspect);
  }

  private previewHeight(): number | string {
    if (this.viewportWidth <= 0 || this.viewportHeight <= 0) return '100%';
    return Math.min(this.viewportHeight, this.viewportWidth / this.previewAspect);
  }

  build() {
    Column() {
      Stack() {
        XComponent({ id: 'checkin-viewfinder', type: XComponentType.SURFACE, controller: this.surface })
          .width(this.previewWidth()).height(this.previewHeight())
          .onLoad(() => { this.surfaceId = this.surface.getXComponentSurfaceId(); this.startPreview(); })
        if (!this.ready) {
          Text(this.previewMessage).fontSize(15).fontColor(Color.White).padding(16).textAlign(TextAlign.Center)
        }
      }.layoutWeight(1).width('100%').backgroundColor('#202124')
        .onAreaChange((_previous: Area, area: Area) => {
          this.viewportWidth = Number(area.width);
          this.viewportHeight = Number(area.height);
          if (this.ready) this.previewAspect = this.camera.rotatePreview();
        })
      if (this.feedback !== '') {
        Text(this.feedback).fontSize(14).fontColor(MUTED).width('100%')
          .padding({ left: 20, right: 20, top: 12 })
      }
      Row() {
        Row() {
          Button('从相册选择', { type: ButtonType.Normal }).id('checkin-camera-album')
            .fontSize(14).fontColor(PERSONA_COLORS[this.group].text).height(48).padding({ left: 4, right: 4 })
            .backgroundColor(Color.Transparent).enabled(!this.busy)
            .onClick(() => { this.pickFromAlbum(); })
        }.layoutWeight(1)
        Button({ type: ButtonType.Circle }) {
          Stack().width(49).height(49).borderRadius(25)
            .backgroundColor(this.ready && !this.busy ? INK : RULE)
            .accessibilityLevel('no')
        }.id('checkin-camera-shutter').width(64).height(64).padding(0).backgroundColor(PAPER)
          .border({ width: 2, color: this.ready && !this.busy ? INK : RULE })
          .accessibilityText('拍照').enabled(this.ready && !this.busy)
          .onClick(() => { this.takePhoto(); })
        Blank().layoutWeight(1)
      }.width('100%').padding({ left: 16, right: 16, top: 16, bottom: 16 })
    }.width('100%').height('100%').backgroundColor(PAPER)
  }
}
