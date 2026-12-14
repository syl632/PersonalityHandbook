import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Appearance } from '../theme/Appearance';
import { AccountProfile } from '../model/Account';
import { Notebook, emptyNotebook } from '../model/Handbook';

export class NotebookStorage {
  private store?: preferences.Preferences;
  private writeQueue: Promise<void> = Promise.resolve();
  private pendingRollback?: () => Promise<void>;

  async open(context: common.UIAbilityContext): Promise<Notebook> {
    this.store = await preferences.getPreferences(context, 'handbook');
    const saved = await this.store.get('notebook', '');
    if (typeof saved !== 'string' || saved.length === 0) {
      return emptyNotebook();
    }
    return JSON.parse(saved) as Notebook;
  }

  async loadAppearance(): Promise<Appearance> {
    const saved = await this.store?.get('appearance', Appearance.System);
    if (saved === Appearance.Light || saved === Appearance.Dark) return saved;
    return Appearance.System;
  }

  async loadAccount(): Promise<AccountProfile> {
    const saved = await this.store?.get('account', '');
    if (typeof saved === 'string' && saved !== '') {
      return JSON.parse(saved) as AccountProfile;
    }
    return { nickname: '校园同学', avatarName: '' };
  }

  saveAccount(account: AccountProfile): Promise<void> {
    return this.write('account', JSON.stringify(account));
  }

  saveAppearance(mode: Appearance): Promise<void> {
    return this.write('appearance', mode);
  }

  save(notebook: Notebook): Promise<void> {
    return this.write('notebook', JSON.stringify(notebook));
  }

  private write(key: string, value: string): Promise<void> {
    const operation = this.writeQueue.then(async () => {
      await this.recover();
      const store = this.store;
      if (store === undefined) throw new Error('Notebook storage is unavailable');
      const existed = await store.has(key);
      const previous = await store.get(key, '');
      try {
        await store.put(key, value);
        await store.flush();
      } catch {
        // Restore the prior snapshot before another operation can flush this store.
        this.pendingRollback = async () => {
          if (existed) await store.put(key, previous);
          else await store.delete(key);
          await store.flush();
        };
        await this.recover();
        throw new Error('Unable to save ' + key);
      }
    });
    this.writeQueue = operation.catch(() => {});
    return operation;
  }

  private async recover(): Promise<void> {
    if (this.pendingRollback === undefined) return;
    await this.pendingRollback();
    this.pendingRollback = undefined;
  }
}
