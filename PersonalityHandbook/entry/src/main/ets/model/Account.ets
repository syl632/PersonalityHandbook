export interface AccountProfile {
  nickname: string;
  avatarName: string;
}

export interface CommunityIdentity {
  nickname: string;
  avatar: Resource;
  avatarUri?: string;
}
