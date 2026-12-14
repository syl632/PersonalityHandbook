import { MOODS, MOOD_ICONS } from '../data/Content';
import { PersonaGroup } from '../model/Handbook';
import { INK, MUTED, ON_PRIMARY, PERSONA_COLORS, PRIMARY, RULE, SURFACE } from '../theme/Palette';
import { FormChoice, FormMessage } from './FormControls';

@Component
export struct CheckInTab {
  @Prop day: string = '';
  @Prop recentCount: number = 0;
  @Prop group: PersonaGroup = PersonaGroup.Green;
  @Prop mood: number = -1;
  @Prop taskDone: number = -1;
  @Prop note: string = '';
  @Prop photoUri: string = '';
  @Prop saved: boolean = false;
  @Prop saving: boolean = false;
  @Prop sharing: boolean = false;
  @Prop message: string = '';
  @BuilderParam taskSection: () => void;
  onMood: (mood: number) => void = () => {};
  onDone: (done: number) => void = () => {};
  onNote: (note: string) => void = () => {};
  onCamera: () => void = () => {};
  onRemovePhoto: () => void = () => {};
  onSave: () => void = () => {};
  onShare: () => void = () => {};

  @Builder photoField() {
    if (this.photoUri !== '') {
      Row({ space: 16 }) {
        Image(this.photoUri).id('checkin-photo-preview').width(94).height(70)
          .objectFit(ImageFit.Cover).backgroundColor(SURFACE).borderRadius(6).accessibilityText('打卡照片预览')
        Button('更换照片', { type: ButtonType.Normal }).fontSize(14).fontColor(PERSONA_COLORS[this.group].text)
          .height(44).padding(0).backgroundColor(Color.Transparent).enabled(!this.saving).onClick(this.onCamera)
        Button('移除照片', { type: ButtonType.Normal }).fontSize(14).fontColor(MUTED)
          .height(44).padding(0).backgroundColor(Color.Transparent).enabled(!this.saving).onClick(this.onRemovePhoto)
      }.width('100%')
    } else {
      Button('＋ 拍照（选填）', { type: ButtonType.Normal }).id('checkin-add-photo')
        .fontSize(14).fontColor(PERSONA_COLORS[this.group].text).height(44).padding(0)
        .backgroundColor(Color.Transparent).enabled(!this.saving).onClick(this.onCamera)
    }
  }

  build() {
    Column({ space: 16 }) {
      Text('今日打卡').fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')
      Text(this.day + ' · 近七天已记录 ' + this.recentCount.toString() + ' 天')
        .fontSize(14).fontColor(MUTED).lineHeight(22).width('100%')
      Text('今天心情怎么样？').fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')
      Row({ space: 6 }) {
        ForEach(MOOD_ICONS, (icon: Resource, index: number) => {
          Button({ type: ButtonType.Normal }) {
            Column({ space: 5 }) {
              Image(icon).width(32).height(32).objectFit(ImageFit.Contain)
                .fillColor(MUTED).accessibilityLevel('no')
              Text(MOODS[index] + (this.mood === index ? ' ✓' : '')).fontSize(13).textAlign(TextAlign.Center)
                .fontColor(INK)
            }.width('100%').padding({ top: 8, bottom: 8 })
          }.layoutWeight(1).constraintSize({ minHeight: 68 }).borderRadius(8).padding({ left: 2, right: 2 })
            .backgroundColor(this.mood === index ? PERSONA_COLORS[this.group].background : Color.Transparent)
            .accessibilityText(MOODS[index] + (this.mood === index ? '，已选中' : ''))
            .enabled(!this.saving).onClick(() => { this.onMood(index); })
        }, (_icon: Resource, index: number) => index.toString())
      }.width('100%')
      Divider().color(RULE)
      this.taskSection()
      Row({ space: 8 }) {
        FormChoice({ label: '完成了', selected: this.taskDone === 1, group: this.group,
          onSelect: () => { this.onDone(1); } })
        FormChoice({ label: '没完成', selected: this.taskDone === 0, group: this.group,
          onSelect: () => { this.onDone(0); } })
      }.width('100%').enabled(!this.saving)
      Divider().color(RULE)
      Text('想记下什么？').fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')
      TextArea({ placeholder: '写一句就好（选填）', text: this.note }).id('checkin-note').fontSize(16)
        .fontColor(INK).backgroundColor(SURFACE).borderRadius(6).height(88).width('100%')
        .maxLength(200).enabled(!this.saving).onChange(this.onNote)
      this.photoField()
      if (this.message !== '') {
        FormMessage({ message: this.message, group: this.group })
      }
      Button(this.saved ? '更新今天的记录' : '保存今天', { type: ButtonType.Normal })
        .fontSize(16).fontWeight(FontWeight.Medium).fontColor(ON_PRIMARY).backgroundColor(PRIMARY)
        .borderRadius(8).height(48).width('100%').enabled(!this.saving && !this.sharing).onClick(this.onSave)
      if (this.saved && this.message === '') {
        Text('今天已记录，可随时修改。').fontSize(14).fontColor(MUTED).lineHeight(22).width('100%')
      }
      if (this.saved) {
        Button('将今日打卡分享到社区 →', { type: ButtonType.Normal }).id('share-check-in')
          .fontSize(15).fontColor(PERSONA_COLORS[this.group].text).height(44).padding(0)
          .backgroundColor(Color.Transparent).enabled(!this.saving && !this.sharing).onClick(this.onShare)
      }
    }.width('100%').alignItems(HorizontalAlign.Start)
  }
}
