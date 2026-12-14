import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { fileIo, fileUri } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';

export class CheckInPhotos {
  private context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  private path(name: string, draft: boolean): string {
    return (draft ? this.context.cacheDir : this.context.filesDir) + '/' + name;
  }

  uri(name: string, draft: boolean = false): string {
    return name === '' ? '' : fileUri.getUriFromPath(this.path(name, draft));
  }

  async pick(): Promise<string> {
    const options = new photoAccessHelper.PhotoSelectOptions();
    options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
    options.maxSelectNumber = 1;
    const result = await new photoAccessHelper.PhotoViewPicker().select(options);
    const selectedUri = result.photoUris[0];
    if (!selectedUri) return '';

    // The selected URI can be opened after the picker callback has returned.
    await new Promise<void>(resolve => { setTimeout(() => { resolve(); }, 0); });
    const name = 'checkin-' + util.generateRandomUUID();
    try {
      const file = await fileIo.open(selectedUri, fileIo.OpenMode.READ_ONLY);
      try {
        await fileIo.copyFile(file.fd, this.path(name, true));
      } finally {
        await fileIo.close(file);
      }
      return name;
    } catch {
      await this.discard(name, true);
      throw new Error('Unable to copy the selected photo');
    }
  }

  async stageCapture(bytes: ArrayBuffer): Promise<string> {
    const name = 'checkin-' + util.generateRandomUUID() + '.jpg';
    try {
      const file = await fileIo.open(this.path(name, true), fileIo.OpenMode.CREATE | fileIo.OpenMode.WRITE_ONLY);
      try {
        const written = await fileIo.write(file.fd, bytes);
        if (written === 0 || written !== bytes.byteLength) throw new Error('Incomplete photo write');
      } finally {
        await fileIo.close(file);
      }
      return name;
    } catch {
      await this.discard(name, true);
      throw new Error('Unable to save the camera photo');
    }
  }

  async keep(name: string): Promise<void> {
    await fileIo.copyFile(this.path(name, true), this.path(name, false));
  }

  async copyForDraft(name: string): Promise<string> {
    const draft = 'post-' + util.generateRandomUUID();
    try {
      await fileIo.copyFile(this.path(name, false), this.path(draft, true));
      return draft;
    } catch {
      await this.discard(draft, true);
      throw new Error('Unable to copy the check-in photo');
    }
  }

  async discard(name: string, draft: boolean = false): Promise<void> {
    if (name === '') return;
    try {
      await fileIo.unlink(this.path(name, draft));
    } catch {
      // The cache or an earlier cleanup may have already removed this file.
    }
  }
}
