import { CommunityIdentity } from '../model/Account';

export const DEFAULT_ACCOUNT_AVATAR = $r('app.media.avatar_tea');

const SAMPLE_ACCOUNTS: Map<string, CommunityIdentity> = new Map<string, CommunityIdentity>([
  ['INFJ', { nickname: '晚风绕操场', avatar: $r('app.media.avatar_shore') }],
  ['INFP', { nickname: '番茄拌饭', avatar: $r('app.media.avatar_dog') }],
  ['ENTP', { nickname: '初稿交了吗', avatar: $r('app.media.avatar_coffee') }],
  ['ESTP', { nickname: '三号球场', avatar: $r('app.media.avatar_trail') }],
  ['ISTJ', { nickname: '桌上一盏灯', avatar: $r('app.media.avatar_book') }],
  ['ENFP', { nickname: '坐窗边吧', avatar: $r('app.media.avatar_flowers') }]
]);

export function communityAccount(persona: string): CommunityIdentity {
  return SAMPLE_ACCOUNTS.get(persona) ?? {
    nickname: '校园同学', avatar: DEFAULT_ACCOUNT_AVATAR
  };
}
