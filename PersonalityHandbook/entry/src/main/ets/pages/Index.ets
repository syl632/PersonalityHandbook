import { AccountAvatar } from '../components/AccountAvatar';
import { CheckInCamera } from '../components/CheckInCamera';
import { CheckInTab } from '../components/CheckInTab';
import { PostComposer } from '../components/PostComposer';
import { CoverRipples } from '../components/CoverRipples';
import { MoodChart } from '../components/MoodChart';
import { common } from '@kit.AbilityKit';
import { KeyboardAvoidMode } from '@kit.ArkUI';
import { COVER, ERROR, INK, MUTED, ON_PRIMARY, PAPER, PERSONA_COLORS, PersonaColors, PRIMARY, RULE, SURFACE } from '../theme/Palette';
import { APPEARANCE_OPTIONS, Appearance, AppearanceOption, applyAppearance } from '../theme/Appearance';
import { ABOUT, MOODS, PERSONAS, PERSONALITY_NOTE, PROJECT_CREDITS, ProjectCredit,
  SAMPLE_POSTS } from '../data/Content';
import { personaPortrait } from '../data/PersonaPortraits';
import { NotebookStorage } from '../data/NotebookStorage';
import { CheckInPhotos } from '../data/CheckInPhotos';
import { communityAccount, DEFAULT_ACCOUNT_AVATAR } from '../data/CommunityAccounts';
import { AccountProfile, CommunityIdentity } from '../model/Account';
import { CheckIn, Notebook, Persona, Post, PostComment, Reply, dayKey, emptyNotebook, recentDays, taskFor } from '../model/Handbook';

interface BottomTab {
  label: string;
  icon: Resource;
  selectedIcon: Resource;
}

const TABS: BottomTab[] = [
  { label: '手册', icon: $r('sys.symbol.book_pages'), selectedIcon: $r('sys.symbol.book_pages_fill') },
  { label: '社区', icon: $r('sys.symbol.message'), selectedIcon: $r('sys.symbol.message_fill') },
  { label: '发布', icon: $r('sys.symbol.plus_circle'), selectedIcon: $r('sys.symbol.plus_circle_fill') },
  { label: '打卡', icon: $r('sys.symbol.checkmark_clipboard'), selectedIcon: $r('sys.symbol.checkmark_clipboard_fill') },
  { label: '我的', icon: $r('sys.symbol.person'), selectedIcon: $r('sys.symbol.person_fill') }
];

const FEED_GAP: number = 10;
const COMMUNITY_POST_KINDS: string[] = ['全部', '困惑', '日常'];

@Entry
@Component
struct Index {
  @State notebook: Notebook = emptyNotebook();
  @State account: AccountProfile = { nickname: '校园同学', avatarName: '' };
  @State nicknameDraft: string = '';
  @State savingAccount: boolean = false;
  @State accountMessage: string = '';
  @State commentsByPost: Map<string, PostComment[]> = new Map<string, PostComment[]>();
  @State loading: boolean = true;
  @State loadError: boolean = false;
  @State saving: boolean = false;
  @State appearance: Appearance = Appearance.System;
  @State savingAppearance: boolean = false;
  @State appearanceError: boolean = false;
  @State message: string = '';
  @State tab: number = 0;
  @State stagedPersona: string = '';
  @State flipped: boolean = false;
  @State selectedDay: string = '';
  @State dayDetailsOpen: boolean = false;
  @State filter: string = '全部';
  @State kindFilter: string = '全部';
  @State questionTopic: string = '';
  @State questionBody: string = '';
  @State dailyBody: string = '';
  @State commentDraft: string = '';
  @State replyTo: string = '';
  @State postKind: string = '困惑';
  @State questionPhoto: string = '';
  @State dailyPhoto: string = '';
  @State preparingPost: boolean = false;
  @State editingTask: boolean = false;
  @State taskDraft: string = '';
  @State mood: number = -1;
  @State taskDone: number = -1;
  @State note: string = '';
  @State savedPhoto: string = '';
  @State draftPhoto: string = '';
  @State foreground: boolean = true;
  @State activeDay: string = dayKey(new Date());
  @State activeDate: Date = new Date();
  private storage: NotebookStorage = new NotebookStorage();
  private photos?: CheckInPhotos;
  private routes: NavPathStack = new NavPathStack();
  private tabScroll: Scroller = new Scroller();
  private previousKeyboardMode: KeyboardAvoidMode = KeyboardAvoidMode.OFFSET;

  aboutToAppear(): void {
    this.load();
  }

  onPageShow(): void {
    this.foreground = true;
    this.refreshDay();
  }

  onPageHide(): void {
    this.foreground = false;
  }

  private async load(): Promise<void> {
    this.loading = true;
    this.loadError = false;
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.photos = new CheckInPhotos(context);
      this.notebook = await this.storage.open(context);
      this.account = await this.storage.loadAccount();
      this.indexComments(this.notebook.comments ?? []);
      await this.restoreAppearance(context);
      this.stagedPersona = this.notebook.persona;
      this.loadTodayForm();
    } catch {
      this.loadError = true;
    } finally {
      this.loading = false;
    }
  }

  private async restoreAppearance(context: common.UIAbilityContext): Promise<void> {
    try {
      const saved = await this.storage.loadAppearance();
      if (saved !== Appearance.System) applyAppearance(context, saved);
      this.appearance = saved;
    } catch {
      this.appearanceError = true;
    }
  }

  private async chooseAppearance(choice: Appearance): Promise<void> {
    if (this.savingAppearance || this.appearance === choice) return;
    this.savingAppearance = true;
    this.appearanceError = false;
    const previous = this.appearance;
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      applyAppearance(context, choice);
      this.appearance = choice;
      await this.storage.saveAppearance(choice);
    } catch {
      this.appearanceError = true;
      applyAppearance(context, previous);
      this.appearance = previous;
    } finally {
      this.savingAppearance = false;
    }
  }

  private async persist(next: Notebook, draftPhoto: string = ''): Promise<boolean> {
    if (this.saving) {
      return false;
    }
    this.saving = true;
    this.message = '';
    next.likes = next.likes ?? this.notebook.likes;
    next.customTask = next.customTask ?? this.notebook.customTask;
    const photos = this.photos;
    try {
      if (draftPhoto !== '' && photos !== undefined) {
        await photos.keep(draftPhoto);
      }
      await this.storage.save(next);
      const commentsChanged = next.comments !== this.notebook.comments;
      this.notebook = next;
      if (commentsChanged) this.indexComments(next.comments ?? []);
      return true;
    } catch {
      if (draftPhoto !== '' && photos !== undefined) {
        await photos.discard(draftPhoto);
      }
      this.message = '保存失败，请重试。';
      return false;
    } finally {
      this.saving = false;
    }
  }

  private persona(): Persona {
    return PERSONAS.find(item => item.type === this.notebook.persona) ?? PERSONAS[0];
  }

  private personaColors(): PersonaColors {
    return PERSONA_COLORS[this.persona().group];
  }

  private todayEntry(): CheckIn | undefined {
    return this.notebook.checkIns.find(item => item.day === this.activeDay);
  }

  private currentTask(): string {
    if (this.notebook.customTask?.day === this.activeDay) return this.notebook.customTask.text;
    return this.todayEntry()?.task ?? taskFor(this.persona(), this.activeDate);
  }

  private async saveCustomTask(): Promise<void> {
    const day = this.activeDay;
    const task = this.taskDraft.trim();
    this.refreshDay();
    if (day !== this.activeDay || task === '') return;
    const previous = this.currentTask();
    const next: Notebook = {
      persona: this.notebook.persona, posts: this.notebook.posts, favorites: this.notebook.favorites,
      checkIns: this.notebook.checkIns, comments: this.notebook.comments, customTask: { day: day, text: task }
    };
    if (await this.persist(next)) {
      if (previous !== task) this.taskDone = -1;
      this.editingTask = false;
      this.message = '自定义任务已保存。';
    }
  }

  private refreshDay(): void {
    const date = new Date();
    const key = dayKey(date);
    if (key !== this.activeDay && !this.saving) {
      this.activeDay = key;
      this.activeDate = date;
      this.dayDetailsOpen = false;
      this.selectedDay = '';
      this.loadTodayForm();
    }
  }

  private loadTodayForm(): void {
    const entry = this.todayEntry();
    this.mood = entry?.mood ?? -1;
    this.taskDone = entry === undefined || entry.task !== this.currentTask() ? -1 : entry.done ? 1 : 0;
    this.editingTask = false;
    this.taskDraft = '';
    this.note = entry?.note ?? '';
    this.removeFormPhoto();
    this.savedPhoto = entry?.photoName ?? '';
  }

  private openCheckInCamera(): void {
    if (this.photos === undefined || this.saving || this.routes.getAllPathName().includes('checkInCamera')) return;
    this.refreshDay();
    this.message = '';
    this.routes.pushPathByName('checkInCamera', this.activeDay);
  }

  private acceptCheckInPhoto(name: string, day: string): void {
    const routes = this.routes.getAllPathName();
    if (routes[routes.length - 1] !== 'checkInCamera') {
      this.photos?.discard(name, true);
      return;
    }
    this.refreshDay();
    if (day === this.activeDay) {
      const oldDraft = this.draftPhoto;
      this.draftPhoto = name;
      this.photos?.discard(oldDraft, true);
    } else {
      this.photos?.discard(name, true);
      this.message = '已进入新的一天，请重新添加照片。';
    }
    this.routes.pop();
  }

  private removeFormPhoto(): void {
    const oldDraft = this.draftPhoto;
    this.draftPhoto = '';
    this.savedPhoto = '';
    this.photos?.discard(oldDraft, true);
  }

  private previewPhotoUri(): string {
    if (this.draftPhoto !== '') return this.photos?.uri(this.draftPhoto, true) ?? '';
    return this.photos?.uri(this.savedPhoto) ?? '';
  }

  private async choosePersona(returnToProfile: boolean): Promise<void> {
    if (this.stagedPersona === '') return;
    const next: Notebook = {
      persona: this.stagedPersona, posts: this.notebook.posts,
      favorites: this.notebook.favorites, checkIns: this.notebook.checkIns, comments: this.notebook.comments
    };
    if (await this.persist(next)) {
      this.flipped = false;
      if (returnToProfile) this.routes.pop();
    }
  }

  private goTab(index: number): void {
    this.refreshDay();
    this.message = '';
    if (index !== this.tab) {
      this.tabScroll.scrollEdge(Edge.Top);
      this.tab = index;
    }
  }

  private posts(): Post[] {
    return this.notebook.posts.concat(SAMPLE_POSTS);
  }

  private identity(persona: string, own: boolean): CommunityIdentity {
    if (!own) return communityAccount(persona);
    return {
      nickname: this.account.nickname, avatar: DEFAULT_ACCOUNT_AVATAR,
      avatarUri: this.photos?.uri(this.account.avatarName)
    };
  }

  private editAccount(): void {
    this.nicknameDraft = this.account.nickname;
    this.accountMessage = '';
    this.routes.pushPathByName('account', '');
  }

  private async saveNickname(): Promise<void> {
    const nickname = this.nicknameDraft.trim();
    if (this.savingAccount || nickname === '') return;
    this.savingAccount = true;
    try {
      const next: AccountProfile = { nickname: nickname, avatarName: this.account.avatarName };
      await this.storage.saveAccount(next);
      this.account = next;
      this.nicknameDraft = nickname;
      this.accountMessage = '昵称已保存。';
    } catch {
      this.accountMessage = '昵称保存失败，请重试。';
    } finally {
      this.savingAccount = false;
    }
  }

  private async changeAvatar(restoreDefault: boolean): Promise<void> {
    const photos = this.photos;
    if (this.savingAccount || photos === undefined) return;
    this.savingAccount = true;
    this.accountMessage = '';
    let draft = '';
    try {
      if (!restoreDefault) {
        draft = await photos.pick();
        if (draft === '') return;
        await photos.keep(draft);
      }
      const previous = this.account.avatarName;
      const next: AccountProfile = { nickname: this.account.nickname, avatarName: draft };
      await this.storage.saveAccount(next);
      this.account = next;
      this.accountMessage = restoreDefault ? '已恢复默认头像。' : '头像已更新。';
      await photos.discard(previous);
    } catch {
      await photos.discard(draft);
      this.accountMessage = '头像更新失败，请重试。';
    } finally {
      await photos.discard(draft, true);
      this.savingAccount = false;
    }
  }

  private async openGithub(handle: string): Promise<void> {
    this.message = '';
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      await context.openLink('https://github.com/' + handle, { appLinkingOnly: false });
    } catch {
      this.message = '暂时无法打开 GitHub，请在浏览器中搜索 @' + handle + '。';
    }
  }

  private filteredPosts(): Post[] {
    return this.posts().filter(post =>
      (this.kindFilter === '全部' || this.kindFilter === this.postKindOf(post)) &&
      (this.filter === '全部' || this.filter === post.persona));
  }

  private postKindOf(post: Post): string {
    return post.kind === '日常' ? '日常' : '困惑';
  }

  private postMeta(post: Post): string {
    const kind = this.postKindOf(post);
    const topic = kind === '困惑' && post.topic !== '' ? ' · ' + post.topic : '';
    return post.persona + ' · ' + kind + topic;
  }

  private openPost(post: Post): void {
    this.message = '';
    this.commentDraft = '';
    this.replyTo = '';
    this.routes.pushPathByName('post', post.id);
  }

  private commentsFor(postId: string): PostComment[] {
    return this.commentsByPost.get(postId) ?? [];
  }

  private indexComments(comments: PostComment[]): void {
    const grouped = new Map<string, PostComment[]>();
    for (const comment of comments) {
      const existing = grouped.get(comment.postId);
      if (existing) {
        existing.push(comment);
      } else {
        grouped.set(comment.postId, [comment]);
      }
    }
    this.commentsByPost = grouped;
  }

  private async publishComment(postId: string): Promise<void> {
    const body = this.commentDraft.trim();
    if (this.saving || body === '') return;

    const comments = this.notebook.comments ?? [];
    const comment: PostComment = {
      id: comments.length.toString(), postId: postId, persona: this.notebook.persona, body: body,
      replyTo: this.replyTo || undefined
    };
    const next: Notebook = {
      persona: this.notebook.persona, posts: this.notebook.posts, favorites: this.notebook.favorites,
      checkIns: this.notebook.checkIns, comments: [comment].concat(comments)
    };
    if (await this.persist(next) && this.routes.getParamByIndex(this.routes.size() - 1) === postId) {
      this.commentDraft = '';
      this.replyTo = '';
    }
  }

  private openPostCamera(): void {
    if (this.photos === undefined || this.saving || this.preparingPost ||
      this.routes.getAllPathName().includes('postCamera')) return;
    this.message = '';
    this.routes.pushPathByName('postCamera', this.postKind);
  }

  private postDraftPhoto(kind: string): string {
    return kind === '日常' ? this.dailyPhoto : this.questionPhoto;
  }

  private replacePostDraftPhoto(kind: string, photo: string): void {
    const previous = this.postDraftPhoto(kind);
    if (kind === '日常') this.dailyPhoto = photo;
    else this.questionPhoto = photo;
    if (previous !== photo) this.photos?.discard(previous, true);
  }

  private acceptPostPhoto(photo: string, kind: string): void {
    const last = this.routes.size() - 1;
    if (this.routes.getAllPathName()[last] !== 'postCamera' || this.routes.getParamByIndex(last) !== kind) {
      this.photos?.discard(photo, true);
      return;
    }
    this.replacePostDraftPhoto(kind, photo);
    this.routes.pop();
  }

  private async prepareCheckInPost(): Promise<void> {
    if (this.saving || this.preparingPost || this.photos === undefined) return;
    this.refreshDay();
    const entry = this.todayEntry();
    if (entry === undefined) {
      this.message = '请先保存今天的打卡，再分享到社区。';
      return;
    }
    this.preparingPost = true;
    try {
      const photo = entry.photoName ? await this.photos.copyForDraft(entry.photoName) : '';
      this.refreshDay();
      if (entry.day !== dayKey(new Date())) {
        await this.photos.discard(photo, true);
        this.message = '已进入新的一天，请先保存今天的打卡。';
        return;
      }
      this.replacePostDraftPhoto('日常', photo);
      this.postKind = '日常';
      this.dailyBody = '今天的心情：' + MOODS[entry.mood] + (entry.note ? '\n' + entry.note : '');
      this.goTab(2);
    } catch {
      this.message = '打卡照片暂时无法读取，请重试。';
    } finally {
      this.preparingPost = false;
    }
  }

  private async publish(): Promise<void> {
    if (this.saving || this.preparingPost) return;
    const kind = this.postKind;
    const body = (kind === '日常' ? this.dailyBody : this.questionBody).trim();
    const photo = this.postDraftPhoto(kind);
    if (kind === '困惑' && (this.questionTopic === '' || body === '')) {
      this.message = '请选择话题并填写正文。';
      return;
    }
    if (kind === '日常' && body === '' && photo === '') {
      this.message = '请填写正文或添加照片。';
      return;
    }
    const post: Post = {
      id: 'local-' + Date.now().toString(), persona: this.notebook.persona,
      topic: kind === '日常' ? '日常' : this.questionTopic, body: body, replies: [], own: true,
      kind: kind, photoName: photo || undefined
    };
    const next: Notebook = {
      persona: this.notebook.persona, posts: [post].concat(this.notebook.posts),
      favorites: this.notebook.favorites, checkIns: this.notebook.checkIns, comments: this.notebook.comments
    };
    if (await this.persist(next, photo)) {
      if (kind === '日常') {
        this.dailyBody = '';
      } else {
        this.questionBody = '';
        this.questionTopic = '';
      }
      this.replacePostDraftPhoto(kind, '');
      this.routes.pushPathByName('published', this.postKindOf(post));
    }
  }

  private async toggleFavorite(id: string): Promise<void> {
    const saved = this.notebook.favorites.includes(id);
    const next: Notebook = {
      persona: this.notebook.persona, posts: this.notebook.posts,
      favorites: saved ? this.notebook.favorites.filter(key => key !== id) : this.notebook.favorites.concat(id),
      checkIns: this.notebook.checkIns, comments: this.notebook.comments
    };
    await this.persist(next);
  }

  private async toggleLike(id: string): Promise<void> {
    const likes = this.notebook.likes ?? [];
    const next: Notebook = {
      persona: this.notebook.persona, posts: this.notebook.posts, favorites: this.notebook.favorites,
      checkIns: this.notebook.checkIns, comments: this.notebook.comments,
      likes: likes.includes(id) ? likes.filter(key => key !== id) : likes.concat(id)
    };
    await this.persist(next);
  }

  private async record(): Promise<void> {
    if (this.saving) return;
    const previousDay = this.activeDay;
    this.refreshDay();
    if (this.activeDay !== previousDay) {
      this.message = '已进入新的一天，请重新填写。';
      return;
    }
    if (this.mood < 0 || this.taskDone < 0) {
      this.message = '请选一个心情，并记录任务有没有完成。';
      return;
    }
    const previousEntry = this.todayEntry();
    const draftPhoto = this.draftPhoto;
    const photoName = draftPhoto !== '' ? draftPhoto : this.savedPhoto;
    const entry: CheckIn = {
      day: this.activeDay, persona: previousEntry?.persona ?? this.notebook.persona,
      task: this.currentTask(), mood: this.mood, done: this.taskDone === 1, note: this.note.trim(),
      photoName: photoName === '' ? undefined : photoName
    };
    const next: Notebook = {
      persona: this.notebook.persona, posts: this.notebook.posts, favorites: this.notebook.favorites,
      comments: this.notebook.comments,
      checkIns: [entry].concat(this.notebook.checkIns.filter(item => item.day !== entry.day))
        .sort((left, right) => right.day.localeCompare(left.day))
    };
    if (await this.persist(next, draftPhoto)) {
      this.savedPhoto = photoName;
      this.draftPhoto = '';
      this.message = '今天的记录已保存。';
      this.photos?.discard(draftPhoto, true);
      if (previousEntry?.photoName !== undefined && previousEntry.photoName !== photoName) {
        this.photos?.discard(previousEntry.photoName);
      }
    }
  }

  private todayCount(): number {
    return recentDays(this.activeDate, this.notebook.checkIns).filter(point => point.entry !== undefined).length;
  }

  @Builder heading(title: string) {
    Text(title).fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).width('100%');
  }

  @Builder section(title: string) {
    Text(title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).width('100%');
  }

  @Builder info(content: string) {
    Text(content).fontSize(14).fontColor(MUTED).lineHeight(22).width('100%');
  }

  @Builder primary(title: string, action: () => void) {
    Button(title, { type: ButtonType.Normal }).fontSize(16).fontWeight(FontWeight.Medium)
      .fontColor(ON_PRIMARY).backgroundColor(PRIMARY).borderRadius(8).height(48).width('100%')
      .enabled(!this.saving).onClick(action);
  }

  @Builder choice(label: () => string, selected: () => boolean, action: () => void) {
    Button(label(), { type: ButtonType.Normal }).fontSize(14)
      .fontWeight(selected() ? FontWeight.Medium : FontWeight.Regular)
      .fontColor(selected() ? this.personaColors().text : MUTED)
      .backgroundColor(selected() ? this.personaColors().background : Color.Transparent)
      .borderRadius(6).height(44).padding({ left: 10, right: 10 })
      .accessibilityText(label() + (selected() ? '，已选中' : '')).onClick(action);
  }

  @Builder feedback() {
    if (this.message !== '') {
      Text(this.message).fontSize(14).fontColor(this.message.endsWith('已保存。') ? this.personaColors().text : ERROR)
        .width('100%').lineHeight(22);
    }
  }

  @Builder selectPersona(returnToProfile: boolean) {
    Scroll() {
      Column({ space: 18 }) {
        this.heading(returnToProfile ? '切换人格' : '你是哪种人格？')
        this.info('选一个你想了解的类型，打开对应手册。')
        ForEach([0, 1, 2, 3, 4, 5, 6, 7], (row: number) => {
          Row({ space: 10 }) {
            this.personaOption(PERSONAS[row * 2])
            this.personaOption(PERSONAS[row * 2 + 1])
          }.width('100%')
        }, (row: number) => row.toString())
        this.feedback()
        Button('确认选择', { type: ButtonType.Normal }).fontSize(16).fontWeight(FontWeight.Medium)
          .fontColor(ON_PRIMARY).backgroundColor(PRIMARY).borderRadius(8).height(48).width('100%')
          .enabled(this.stagedPersona !== '' && !this.saving)
          .onClick(() => { this.choosePersona(returnToProfile); })
      }.width('100%').padding({ left: 20, right: 20, top: 24, bottom: 24 })
    }.scrollBar(BarState.Off).width('100%').height('100%')
  }

  @Builder personaOption(persona: Persona) {
    Column({ space: 4 }) {
      Text(persona.type + (this.stagedPersona === persona.type ? '  ✓' : ''))
        .fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK)
      Text(persona.title).fontSize(14).fontColor(MUTED).maxLines(2)
    }.alignItems(HorizontalAlign.Start).padding(12).constraintSize({ minHeight: 66 })
      .backgroundColor(this.stagedPersona === persona.type ? PERSONA_COLORS[persona.group].background : SURFACE)
      .borderRadius(6).layoutWeight(1).onClick(() => { this.stagedPersona = persona.type; })
  }

  @Builder handbook() {
    this.heading('人格生存手册')
    Column() {
      Row({ space: 12 }) {
        if (this.flipped) {
          Text(this.persona().back).fontSize(18).lineHeight(27).fontColor(MUTED).layoutWeight(1)
          Stack() {
            Image(personaPortrait(this.persona().type)).width(96).height(112)
              .objectFit(ImageFit.Contain).accessibilityText(this.persona().type + ' 人格形象')
          }.width(112).height(112)
        } else {
          Column({ space: 4 }) {
            Text(this.persona().type).fontSize(48).fontWeight(FontWeight.Bold)
              .fontColor(this.personaColors().text)
            Row({ space: 6 }) {
              Text(this.persona().title).fontSize(19).fontColor(MUTED).lineHeight(27)
              Text(this.persona().emoji).fontSize(22).accessibilityLevel('no')
            }
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Stack() {
            CoverRipples({ group: this.persona().group })
          }.width(112).height(112)
        }
      }.width('100%').constraintSize({ minHeight: 112 })
      Row() {
        Text(this.flipped ? '翻回正面 ↗' : '翻面 ↗').fontSize(14).fontColor(this.personaColors().text)
      }.width('100%').height(40).justifyContent(FlexAlign.End)
    }.width('100%').alignItems(HorizontalAlign.Start)
      .padding({ left: 18, right: 18, top: 14, bottom: 6 })
      .backgroundColor(this.flipped ? this.personaColors().background : COVER)
      .borderRadius(10).onClick(() => { this.flipped = !this.flipped; })
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.persona().tags, (tag: string) => {
        Text('#' + tag).fontSize(14).fontWeight(FontWeight.Medium)
          .fontColor(this.personaColors().text)
          .backgroundColor(this.personaColors().background)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 }).borderRadius(14)
          .margin({ right: 8, bottom: 4 })
      }, (tag: string) => this.notebook.persona + ':' + tag)
    }.width('100%')
    Divider().color(RULE)
    Row({ space: 10 }) {
      Text(this.todayEntry() === undefined ? '今日未打卡' : '今日已打卡')
        .fontSize(14).fontColor(INK).layoutWeight(1)
      Button(this.todayEntry() === undefined ? '前往打卡 →' : '更新打卡 →', { type: ButtonType.Normal })
        .fontSize(14).fontColor(this.personaColors().text)
        .backgroundColor(Color.Transparent).padding(0).height(44)
        .onClick(() => { this.goTab(3); })
    }.width('100%').padding({ left: 12, right: 12 }).backgroundColor(SURFACE).borderRadius(8)
    this.section('近七天心情趋势')
    if (this.todayCount() > 0) {
      this.info('点圆点查看当天小记')
    }
    MoodChart({
      points: recentDays(this.activeDate, this.notebook.checkIns),
      selectedDay: this.selectedDay,
      group: this.persona().group,
      onSelect: (day: string) => {
        this.selectedDay = day;
        this.dayDetailsOpen = true;
      }
    }).bindSheet($$this.dayDetailsOpen, this.trendDetails(), {
      height: SheetSize.MEDIUM,
      detents: [SheetSize.MEDIUM, SheetSize.LARGE],
      title: { title: '打卡详情' },
      backgroundColor: PAPER,
      showClose: true
    })
    if (this.todayCount() === 0) {
      this.info('打卡后，这里会显示最近七天的心情。')
    }
    Divider().color(RULE)
    this.dailyTask()
    Button('致独特的你 ›', { type: ButtonType.Normal }).fontSize(14).fontColor(MUTED)
      .height(44).padding(0).backgroundColor(Color.Transparent)
      .onClick(() => { this.routes.pushPathByName('personalityNote', ''); })
  }

  @Builder dailyTask() {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Text(this.notebook.customTask?.day === this.activeDay ? '今日自定义任务' : '今日随机任务')
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).layoutWeight(1)
        Button(this.editingTask ? '取消' : '自定义', { type: ButtonType.Normal }).height(44).padding(0)
          .fontSize(14).fontColor(this.personaColors().text).backgroundColor(Color.Transparent)
          .enabled(!this.saving)
          .onClick(() => {
            this.editingTask = !this.editingTask;
            this.taskDraft = this.notebook.customTask?.day === this.activeDay ? this.notebook.customTask.text : '';
            this.message = '';
          })
      }.width('100%')
      Text(this.currentTask()).fontSize(17).lineHeight(25).fontColor(INK).width('100%')
      if (this.editingTask) {
        Row({ space: 8 }) {
          TextInput({ text: this.taskDraft, placeholder: '写下今天想做的事' }).fontSize(15)
            .backgroundColor(PAPER).fontColor(INK).layoutWeight(1).maxLength(60)
            .onChange((value: string) => { this.taskDraft = value; })
          Button('保存', { type: ButtonType.Normal }).height(44).borderRadius(8)
            .fontColor(ON_PRIMARY).backgroundColor(PRIMARY).enabled(!this.saving && this.taskDraft.trim() !== '')
            .onClick(() => { this.saveCustomTask(); })
        }.width('100%')
        if (this.tab === 0) this.feedback()
      }
    }.width('100%').padding({ left: 14, right: 14, top: 4, bottom: 14 })
      .backgroundColor(SURFACE).borderRadius(8)
  }

  private entryForDay(day: string): CheckIn | undefined {
    return this.notebook.checkIns.find(entry => entry.day === day);
  }

  private entrySummary(entry: CheckIn | undefined): string {
    if (entry === undefined) return '这天没有打卡。';
    return entry.persona + ' · ' + MOODS[entry.mood] + ' · ' + (entry.done ? '任务已完成' : '任务未完成');
  }

  @Builder trendDetails() {
    Scroll() {
      Column() {
        this.dayDetails(() => this.selectedDay, () => this.entryForDay(this.selectedDay), false)
      }.width('100%').padding({ left: 20, right: 20, top: 8, bottom: 20 })
    }.width('100%').scrollBar(BarState.Off)
  }

  @Builder dayDetails(day: () => string, entry: () => CheckIn | undefined, inHistory: boolean) {
    Column({ space: 6 }) {
      if (inHistory) {
        this.authorHeader(() => this.identity(this.notebook.persona, true), this.entrySummary(entry()), 38, day())
      } else {
        Text(day()).fontSize(15).fontColor(INK).fontWeight(FontWeight.Bold).width('100%')
        Text(this.entrySummary(entry())).fontSize(14).fontColor(MUTED).lineHeight(22).width('100%')
      }
      if (entry()) {
        Text(entry()?.task ?? '').fontSize(14).fontColor(MUTED).lineHeight(22).width('100%')
        if (entry()?.note) {
          Text(entry()?.note ?? '').fontSize(16).fontColor(INK).lineHeight(24).width('100%')
        }
        if (entry()?.photoName) {
          Image(this.photos?.uri(entry()?.photoName ?? '') ?? '')
            .id('record-photo').width('100%').height(164).objectFit(ImageFit.Contain)
            .borderRadius(6).accessibilityText('当天的打卡照片')
        }
      }
    }.width('100%')
  }

  @Styles feedItem() {
    .width('100%')
    .backgroundColor(PAPER)
  }

  @Builder emptyFeed(message: string) {
    Column() {
      this.info(message)
    }.width('100%').padding({ left: 20, right: 20 })
  }

  @Builder historyList() {
    if (this.notebook.checkIns.length === 0) {
      this.emptyFeed('还没有打卡。记录一次心情后，就能在这里回看。')
    } else {
      Column({ space: FEED_GAP }) {
        ForEach(this.notebook.checkIns, (entry: CheckIn) => {
          Column() {
            this.dayDetails(() => entry.day, () => entry, true)
          }.feedItem().padding({ left: 20, right: 20, top: 14, bottom: 14 })
        }, (entry: CheckIn, index: number) => entry.day + ':' + index)
      }.width('100%').backgroundColor(SURFACE)
    }
  }

  @Builder community() {
    Column() {
      this.heading('社区')
    }.width('100%').padding({ left: 20, right: 20 })
    Column({ space: 6 }) {
      Row({ space: 3 }) {
        ForEach(COMMUNITY_POST_KINDS, (kind: string) => {
          Button(kind, { type: ButtonType.Normal }).layoutWeight(1).height(44).borderRadius(6).fontSize(15)
            .backgroundColor(this.kindFilter === kind ? PAPER : Color.Transparent)
            .fontColor(this.kindFilter === kind ? this.personaColors().text : MUTED)
            .fontWeight(this.kindFilter === kind ? FontWeight.Medium : FontWeight.Regular)
            .accessibilityText((kind === '全部' ? '全部帖子' : kind) + (this.kindFilter === kind ? '，已选中' : ''))
            .onClick(() => { this.kindFilter = kind; })
        }, (kind: string) => kind)
      }.width('100%').padding(3).backgroundColor(SURFACE).borderRadius(8)
      Scroll() {
        Row({ space: 4 }) {
          this.choice(() => '全部人格', () => this.filter === '全部', () => { this.filter = '全部'; })
          ForEach(PERSONAS, (persona: Persona) => {
            this.choice(() => persona.type, () => this.filter === persona.type, () => { this.filter = persona.type; })
          }, (persona: Persona) => persona.type)
        }
      }.scrollable(ScrollDirection.Horizontal).scrollBar(BarState.Off).width('100%').height(44)
    }.width('100%').padding({ left: 20, right: 20 })
    this.postList(() => this.filteredPosts(), '这个筛选下还没有帖子。')
  }

  private commentCount(post: Post): number {
    return post.replies.length + this.commentsFor(post.id).length;
  }

  @Builder likeAction(post: Post) {
    this.postAction($r('sys.symbol.heart'), $r('sys.symbol.heart_fill'), $r('app.color.handbook_like'), '点赞',
      post.initialLikes ?? 0, () => this.notebook.likes?.includes(post.id) ?? false,
      () => { this.toggleLike(post.id); })
  }

  @Builder feedActions(post: Post) {
    Row({ space: 6 }) {
      Button({ type: ButtonType.Normal }) {
        Row({ space: 5 }) {
          SymbolGlyph($r('sys.symbol.message')).fontSize(20).fontColor([MUTED]).accessibilityLevel('no')
          Text(this.commentCount(post).toString()).fontSize(13).fontColor(MUTED)
            .constraintSize({ minWidth: 16 }).maxLines(1).accessibilityLevel('no')
        }
      }.height(44).constraintSize({ minWidth: 44 }).padding({ left: 7, right: 7 })
        .backgroundColor(Color.Transparent).borderRadius(8)
        .accessibilityText('查看评论，当前 ' + this.commentCount(post) + ' 条')
        .onClick(() => { this.openPost(post); })
      this.likeAction(post)
    }.width('100%').justifyContent(FlexAlign.End)
  }

  @Builder postList(posts: () => Post[], empty: string) {
    if (posts().length === 0) {
      this.emptyFeed(empty)
    } else {
      Column({ space: FEED_GAP }) {
        ForEach(posts(), (post: Post) => {
          Column({ space: 3 }) {
            Column({ space: 7 }) {
              this.authorHeader(() => this.identity(post.persona, post.own), this.postMeta(post), 38)
              Text(post.body || '分享了一张照片').fontSize(16).fontColor(INK)
                .lineHeight(24).maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%')
              if (post.photoName) {
                Text('有照片').fontSize(13).fontColor(MUTED).lineHeight(20).width('100%')
              }
            }.width('100%').onClick(() => { this.openPost(post); })
            this.feedActions(post)
          }.feedItem().padding({ left: 20, right: 20, top: 14, bottom: 3 })
        }, (post: Post, index: number) => post.id + ':' + index)
      }.width('100%').backgroundColor(SURFACE)
    }
  }

  @Builder composer() {
    PostComposer({
      persona: this.notebook.persona, group: this.persona().group,
      kind: this.postKind, topic: this.questionTopic, questionBody: this.questionBody, dailyBody: this.dailyBody,
      photoUri: this.photos?.uri(this.postDraftPhoto(this.postKind), true) ?? '',
      busy: this.saving || this.preparingPost, message: this.message,
      onKind: (kind: string) => { this.postKind = kind; this.message = ''; },
      onTopic: (topic: string) => { this.questionTopic = topic; this.message = ''; },
      onBody: (kind: string, body: string) => {
        if (kind === '困惑') this.questionBody = body;
        else this.dailyBody = body;
        this.message = '';
      },
      onCamera: () => { this.openPostCamera(); },
      onRemovePhoto: () => { this.replacePostDraftPhoto(this.postKind, ''); },
      onPublish: () => { this.publish(); }
    })
  }

  @Builder checkIn() {
    CheckInTab({
      day: this.activeDay, recentCount: this.todayCount(), group: this.persona().group,
      mood: this.mood, taskDone: this.taskDone, note: this.note, photoUri: this.previewPhotoUri(),
      saved: this.todayEntry() !== undefined, saving: this.saving, sharing: this.preparingPost, message: this.message,
      taskSection: () => { this.dailyTask() },
      onMood: (mood: number) => { this.mood = mood; this.message = ''; },
      onDone: (done: number) => { this.taskDone = done; this.message = ''; },
      onNote: (note: string) => {
        if (note !== this.note) {
          this.note = note;
          this.message = '';
        }
      },
      onCamera: () => { this.openCheckInCamera(); },
      onRemovePhoto: () => { this.removeFormPhoto(); this.message = ''; },
      onSave: () => { this.record(); },
      onShare: () => { this.prepareCheckInPost(); }
    })
  }
  @Builder profileLink(title: string, route: string) {
    Row() {
      Text(title).fontSize(17).fontColor(INK).layoutWeight(1)
      if (route === 'appearance') {
        Text(APPEARANCE_OPTIONS.find(option => option.mode === this.appearance)?.label ?? '跟随系统')
          .fontSize(14).fontColor(MUTED).margin({ right: 9 })
      }
      Text('›').fontSize(23).fontColor(MUTED)
    }.width('100%').height(52).onClick(() => {
      this.message = '';
      this.stagedPersona = this.notebook.persona;
      this.routes.pushPathByName(route, '');
    })
    Divider().color(RULE)
  }

  @Builder profile() {
    this.heading('我的')
    Row({ space: 8 }) {
      Row() {
        this.authorHeader(() => this.identity(this.notebook.persona, true),
          this.notebook.persona + ' · ' + this.persona().title, 54)
      }.layoutWeight(1)
      Button('编辑资料', { type: ButtonType.Normal }).fontSize(14).fontColor(this.personaColors().text)
        .backgroundColor(Color.Transparent).height(44).padding({ left: 6, right: 0 })
        .onClick(() => { this.editAccount(); })
    }.width('100%').padding({ top: 4, bottom: 8 })
    this.profileLink('我发布的帖子', 'mine')
    this.profileLink('我的收藏', 'favorites')
    this.profileLink('我的打卡历史', 'history')
    this.profileLink('切换人格类型', 'persona')
    this.profileLink('外观', 'appearance')
    this.profileLink('关于我们', 'about')
  }

  @Builder authorHeader(author: () => CommunityIdentity, detail: string, avatarSize: number, date?: string) {
    Row({ space: 10 }) {
      AccountAvatar({ identity: author(), diameter: avatarSize })
      Column({ space: 3 }) {
        Row({ space: 8 }) {
          Text(author().nickname).fontSize(avatarSize >= 50 ? 20 : 15).fontWeight(FontWeight.Medium)
            .fontColor(INK).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).layoutWeight(1)
          if (date) {
            Text(date).fontSize(13).fontColor(MUTED).maxLines(1)
          }
        }.width('100%')
        Text(detail).fontSize(12).fontColor(MUTED)
          .maxLines(avatarSize >= 50 || date ? 2 : 1).textOverflow({ overflow: TextOverflow.Ellipsis }).width('100%')
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
    }.width('100%')
  }

  @Builder editAccountPage() {
    Row({ space: 14 }) {
      AccountAvatar({ identity: this.identity(this.notebook.persona, true), diameter: 62 })
      Column({ space: 2 }) {
        Button('从相册更换头像', { type: ButtonType.Normal }).fontSize(15).height(44)
          .backgroundColor(Color.Transparent).fontColor(this.personaColors().text).padding(0)
          .enabled(!this.savingAccount).onClick(() => { this.changeAvatar(false); })
        if (this.account.avatarName !== '') {
          Button('恢复默认头像', { type: ButtonType.Normal }).fontSize(14).height(44)
            .backgroundColor(Color.Transparent).fontColor(MUTED).padding(0)
            .enabled(!this.savingAccount).onClick(() => { this.changeAvatar(true); })
        }
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)
    }.width('100%')
    this.section('昵称')
    TextInput({ text: this.nicknameDraft, placeholder: '输入昵称' }).id('account-nickname')
      .maxLength(20).width('100%').height(48).fontSize(16).fontColor(INK)
      .backgroundColor(SURFACE).borderRadius(8).enabled(!this.savingAccount)
      .onChange((value: string) => { this.nicknameDraft = value; this.accountMessage = ''; })
    Button('保存昵称', { type: ButtonType.Normal }).id('save-nickname')
      .fontSize(16).fontWeight(FontWeight.Medium).fontColor(ON_PRIMARY).backgroundColor(PRIMARY)
      .borderRadius(8).height(48).width('100%')
      .enabled(!this.savingAccount && this.nicknameDraft.trim() !== '' && this.nicknameDraft.trim() !== this.account.nickname)
      .onClick(() => { this.saveNickname(); })
    if (this.accountMessage !== '') {
      Text(this.accountMessage).fontSize(14).fontColor(this.accountMessage.includes('失败') ? ERROR : MUTED)
    }
  }

  @Builder appearanceSettings() {
    Column() {
      ForEach(APPEARANCE_OPTIONS, (option: AppearanceOption) => {
        Button({ type: ButtonType.Normal }) {
          Row() {
            Text(option.label).fontSize(17).layoutWeight(1)
              .fontColor(this.appearance === option.mode ? this.personaColors().text : INK)
            if (this.appearance === option.mode) {
              Text('✓').fontSize(17).fontColor(this.personaColors().text).accessibilityLevel('no')
            }
          }.width('100%').padding({ left: 12, right: 12 })
        }.id('appearance-' + option.mode).width('100%').height(52).padding(0)
          .backgroundColor(this.appearance === option.mode ? this.personaColors().background : Color.Transparent)
          .borderRadius(8).enabled(!this.savingAppearance)
          .accessibilityText(option.label + (this.appearance === option.mode ? '，已选中' : ''))
          .onClick(() => { this.chooseAppearance(option.mode); })
      }, (option: AppearanceOption) => option.mode)
    }.width('100%')
    if (this.appearanceError) {
      Text('外观设置暂时无法保存，请重试。').fontSize(14).fontColor(ERROR).width('100%')
    }
  }

  @Builder commentRow(persona: string, body: string, replyTo: string = '', own: boolean = false) {
    Column({ space: 2 }) {
      Row({ space: 8 }) {
        Row() {
          this.authorHeader(() => this.identity(persona, own), persona + (own ? ' · 我' : ''), 32)
        }.layoutWeight(1)
        if (!own) {
          Button('回复', { type: ButtonType.Normal }).fontSize(14).fontColor(this.personaColors().text)
            .backgroundColor(Color.Transparent).height(44)
            .onClick(() => {
              this.replyTo = persona;
              this.getUIContext().getFocusController().requestFocus('comment-draft');
            })
        }
      }.width('100%')
      Column({ space: 2 }) {
        if (replyTo !== '') {
          Text('回复 ' + communityAccount(replyTo).nickname).fontSize(13).fontColor(MUTED).width('100%')
        }
        Text(body).fontSize(16).fontColor(INK).lineHeight(24).width('100%')
      }.width('100%').padding({ left: 42 })
    }.width('100%')
  }

  @Builder postAction(icon: Resource, selectedIcon: Resource, selectedColor: Resource, label: string,
    initialCount: number, isActive: () => boolean, action: () => void) {
    Button({ type: ButtonType.Normal }) {
      Row({ space: 5 }) {
        if (isActive()) {
          SymbolGlyph(selectedIcon).fontSize(21).fontColor([selectedColor]).accessibilityLevel('no')
        } else {
          SymbolGlyph(icon).fontSize(21).fontColor([MUTED]).accessibilityLevel('no')
        }
        Text((initialCount + (isActive() ? 1 : 0)).toString())
          .fontSize(13).fontColor(MUTED).constraintSize({ minWidth: 16 }).maxLines(1).accessibilityLevel('no')
      }
    }.height(44).constraintSize({ minWidth: 44 }).padding({ left: 7, right: 7 })
      .backgroundColor(Color.Transparent).borderRadius(8)
      .accessibilityText((isActive() ? '取消' : '') + label + '，当前 ' + (initialCount + (isActive() ? 1 : 0)) + ' 次')
      .enabled(!this.saving).onClick(action)
  }

  @Builder postDetail(post: Post | undefined) {
    if (post) {
      this.authorHeader(() => this.identity(post.persona, post.own),
        this.postMeta(post) + (post.own ? ' · 我' : ''), 42)
      if (post.body !== '') {
        Text(post.body).fontSize(22).fontWeight(FontWeight.Medium).fontColor(INK).lineHeight(32).width('100%')
      }
      if (post.photoName) {
        Image(this.photos?.uri(post.photoName) ?? '').width('100%').height(220)
          .objectFit(ImageFit.Contain).backgroundColor(SURFACE).borderRadius(8).accessibilityText('帖子配图')
      }
      Divider().color(RULE)
      Row() {
        Text(this.commentCount(post) + ' 条评论')
          .fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).layoutWeight(1)
        this.likeAction(post)
        this.postAction($r('sys.symbol.star'), $r('sys.symbol.star_fill'), $r('app.color.handbook_favorite'), '收藏',
          post.initialFavorites ?? 0, () => this.notebook.favorites.includes(post.id),
          () => { this.toggleFavorite(post.id); })
      }.width('100%')
      if (this.commentCount(post) === 0) {
        this.info('还没有评论。')
      }
      ForEach(this.commentsFor(post.id), (comment: PostComment) => {
        this.commentRow(comment.persona, comment.body, comment.replyTo ?? '', true)
      }, (comment: PostComment) => comment.id)
      ForEach(post.replies, (reply: Reply) => {
        this.commentRow(reply.persona, reply.body)
      }, (reply: Reply, index: number) => index.toString())
    } else {
      this.info('没有找到这条帖子。')
    }
  }

  @Builder commentComposer(postId: string) {
    Column({ space: 6 }) {
      this.feedback()
      if (this.replyTo !== '') {
        Row() {
          Text('回复 ' + communityAccount(this.replyTo).nickname).fontSize(14).fontColor(INK).layoutWeight(1)
          Button('取消回复', { type: ButtonType.Normal }).fontSize(14).fontColor(MUTED)
            .backgroundColor(Color.Transparent).height(44)
            .onClick(() => { this.replyTo = ''; })
        }.width('100%')
      }
      Row({ space: 10 }) {
        TextArea({ text: this.commentDraft, placeholder: '写评论…' })
          .id('comment-draft').accessibilityText('写评论').layoutWeight(1).height(54)
          .fontSize(16).fontColor(INK).backgroundColor(SURFACE).borderRadius(8).maxLength(150)
          .enabled(!this.saving)
          .onChange((value: string) => { this.commentDraft = value; this.message = ''; })
        Button('发送', { type: ButtonType.Normal })
          .id('send-comment').height(44).width(64).fontSize(15).borderRadius(8)
          .backgroundColor(PRIMARY).fontColor(ON_PRIMARY)
          .enabled(!this.saving && this.commentDraft.trim() !== '')
          .onClick(() => { this.publishComment(postId); })
      }.width('100%')
    }.width('100%').padding({ left: 20, right: 20, top: 8, bottom: 12 })
      .borderWidth({ top: 1 }).borderColor(RULE).backgroundColor(PAPER)
      .onAppear(() => {
        const context = this.getUIContext();
        this.previousKeyboardMode = context.getKeyboardAvoidMode();
        context.setKeyboardAvoidMode(KeyboardAvoidMode.RESIZE);
      })
      .onDisAppear(() => { this.getUIContext().setKeyboardAvoidMode(this.previousKeyboardMode); })
  }

  @Builder aboutPage() {
    this.heading('人格生存手册')
    this.info(ABOUT)
    Divider().color(RULE)
    this.section('开发团队')
    this.feedback()
    ForEach(PROJECT_CREDITS, (member: ProjectCredit) => {
      Column() {
        Text(member.name + ' · ' + member.role).fontSize(16).fontWeight(FontWeight.Bold)
          .fontColor(INK).width('100%').margin({ bottom: 4 })
        this.info(member.contribution)
        Button({ type: ButtonType.Normal }) {
          Row({ space: 7 }) {
            SymbolGlyph($r('sys.symbol.link')).fontSize(16).fontColor([this.personaColors().text])
              .accessibilityLevel('no')
            Text('GitHub · @' + member.github).fontSize(14).fontColor(this.personaColors().text)
          }
        }.constraintSize({ minHeight: 44 }).backgroundColor(Color.Transparent).padding(0)
          .accessibilityText('打开' + member.name + '的 GitHub 主页，' + member.github)
          .onClick(() => { this.openGithub(member.github); })
        if (member.email) {
          Row({ space: 7 }) {
            SymbolGlyph($r('sys.symbol.envelope')).fontSize(16).fontColor([MUTED]).accessibilityLevel('no')
            Text(member.email).fontSize(14).fontColor(MUTED).layoutWeight(1)
              .copyOption(CopyOptions.LocalDevice).accessibilityText('邮箱，' + member.email)
          }.width('100%')
        }
      }.width('100%').alignItems(HorizontalAlign.Start).padding({ bottom: 8 })
    }, (member: ProjectCredit) => member.name)
  }

  @Builder destination(name: string, param: Object) {
    NavDestination() {
      if (name === 'checkInCamera' || name === 'postCamera') {
        CheckInCamera({
          photos: this.photos,
          foreground: this.foreground,
          group: this.persona().group,
          onSelected: (photo: string) => {
            if (name === 'postCamera') this.acceptPostPhoto(photo, param as string);
            else this.acceptCheckInPhoto(photo, param as string);
          }
        })
      } else if (name === 'persona') {
        this.selectPersona(true)
      } else if (name === 'post') {
        Column() {
          Scroll() {
            Column({ space: 16 }) {
              this.postDetail(this.posts().find(item => item.id === param as string))
            }.width('100%').alignItems(HorizontalAlign.Start)
              .padding({ left: 20, right: 20, top: 12, bottom: 20 })
          }.width('100%').layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
          if (this.posts().some(item => item.id === param as string)) {
            this.commentComposer(param as string)
          }
        }.width('100%').height('100%')
      } else {
        Scroll() {
          Column({ space: 16 }) {
            if (name === 'published') {
              this.heading('发布成功')
              this.info('这条帖子已保存到当前设备。')
              this.primary('去社区看看', () => {
                this.filter = '全部';
                this.kindFilter = param as string;
                this.goTab(1);
                this.routes.pop();
              })
            } else if (name === 'history') {
              this.historyList()
            } else if (name === 'mine') {
              this.postList(() => this.notebook.posts, '你还没有发过帖子。')
            } else if (name === 'favorites') {
              this.postList(() => this.posts().filter(post => this.notebook.favorites.includes(post.id)), '你还没有收藏帖子。')
            } else if (name === 'appearance') {
              this.appearanceSettings()
            } else if (name === 'account') {
              this.editAccountPage()
            } else if (name === 'personalityNote') {
              ForEach(PERSONALITY_NOTE, (paragraph: string) => {
                this.info(paragraph)
              }, (paragraph: string) => paragraph)
            } else if (name === 'about') {
              this.aboutPage()
            }
          }.width('100%').alignItems(HorizontalAlign.Start)
            .padding(name === 'history' || name === 'mine' || name === 'favorites' ?
              { bottom: 24 } : { left: 20, right: 20, top: 12, bottom: 24 })
        }.width('100%').height('100%').scrollBar(BarState.Off)
          .align(name === 'published' ? Alignment.Center : Alignment.Top)
      }
    }.title(name === 'checkInCamera' || name === 'postCamera' ? '拍照' : name === 'post' ? '帖子详情' : name === 'history' ? '我的打卡历史' :
      name === 'mine' ? '我发布的帖子' : name === 'favorites' ? '我的收藏' :
      name === 'account' ? '编辑资料' :
      name === 'personalityNote' ? '致独特的你' : name === 'appearance' ? '外观' : name === 'about' ? '关于我们' : name === 'persona' ? '人格设置' : '已发布')
      .backgroundColor(PAPER)
  }

  @Builder bottomBar() {
    Divider().color(RULE)
    Row() {
      ForEach(TABS, (item: BottomTab, index: number) => {
        Button({ type: ButtonType.Normal }) {
          Column({ space: 3 }) {
            if (this.tab === index) {
              SymbolGlyph(item.selectedIcon).fontSize(23)
                .fontColor([this.personaColors().text]).accessibilityLevel('no')
            } else {
              SymbolGlyph(item.icon).fontSize(23).fontColor([MUTED]).accessibilityLevel('no')
            }
            Text(item.label).fontSize(12).maxLines(1)
              .fontColor(this.tab === index ? this.personaColors().text : MUTED)
              .fontWeight(this.tab === index ? FontWeight.Medium : FontWeight.Regular)
          }.width('100%')
        }.id('bottom-tab-' + index).layoutWeight(1).height(58).padding(0)
          .borderRadius(0).backgroundColor(Color.Transparent)
          .accessibilityText(item.label + (this.tab === index ? '，已选中' : ''))
          .onClick(() => { this.goTab(index); })
      }, (item: BottomTab) => item.label)
    }.width('100%').backgroundColor(PAPER)
  }

  build() {
    Navigation(this.routes) {
      if (this.loading) {
        Column({ space: 14 }) {
          LoadingProgress().width(30).height(30).color(this.personaColors().text)
          Text('正在打开手册…').fontSize(16).fontColor(MUTED)
        }.width('100%').height('100%').justifyContent(FlexAlign.Center)
      } else if (this.loadError) {
        Column({ space: 16 }) {
          this.heading('暂时无法打开手册')
          this.info('读取本机记录失败，请重试。')
          this.primary('重试', () => { this.load(); })
        }.width('100%').padding(20)
      } else if (this.notebook.persona === '') {
        this.selectPersona(false)
      } else {
        Column() {
          Scroll(this.tabScroll) {
            Column({ space: this.tab === 0 ? 12 : 16 }) {
              if (this.tab === 0) {
                this.handbook()
              } else if (this.tab === 1) {
                this.community()
              } else if (this.tab === 2) {
                this.composer()
              } else if (this.tab === 3) {
                this.checkIn()
              } else {
                this.profile()
              }
            }.width('100%').alignItems(HorizontalAlign.Start)
              .padding({ left: this.tab === 1 ? 0 : 20, right: this.tab === 1 ? 0 : 20, top: 23, bottom: 24 })
          }.width('100%').layoutWeight(1).align(Alignment.Top).scrollBar(BarState.Off)
          this.bottomBar()
        }.width('100%').height('100%')
      }
    }.hideTitleBar(true).mode(NavigationMode.Stack).navDestination(this.destination)
      .width('100%').height('100%').backgroundColor(PAPER)
  }
}
