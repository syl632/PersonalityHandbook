import { DEFAULT_ACCOUNT_AVATAR } from '../data/CommunityAccounts';
import { CommunityIdentity } from '../model/Account';
import { SURFACE } from '../theme/Palette';

@Component
export struct AccountAvatar {
  @Prop identity: CommunityIdentity = { nickname: '同学', avatar: DEFAULT_ACCOUNT_AVATAR };
  @Prop diameter: number = 38;

  build() {
    Stack() {
      Image(this.identity.avatar).width('100%').height('100%').objectFit(ImageFit.Cover)
      if (this.identity.avatarUri) {
        Image(this.identity.avatarUri)
          .width('100%').height('100%').objectFit(ImageFit.Cover)
      }
    }
    .width(this.diameter).height(this.diameter).borderRadius(this.diameter / 2).clip(true)
    .backgroundColor(SURFACE)
    .accessibilityLevel('no')
  }
}
