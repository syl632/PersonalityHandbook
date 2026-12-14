import { TOPICS } from '../data/Content';
import { PersonaGroup } from '../model/Handbook';
import { INK, MUTED, ON_PRIMARY, PERSONA_COLORS, PRIMARY, SURFACE } from '../theme/Palette';
import { FormChoice, FormMessage } from './FormControls';

@Component
export struct PostComposer {
  @Prop persona: string = '';
  @Prop group: PersonaGroup = PersonaGroup.Green;
  @Prop kind: string = '困惑';
  @Prop topic: string = '';
  @Prop questionBody: string = '';
  @Prop dailyBody: string = '';
  @Prop photoUri: string = '';
  @Prop busy: boolean = false;
  @Prop message: string = '';
  onKind: (kind: string) => void = () => {};
  onTopic: (topic: string) => void = () => {};
  onBody: (kind: string, body: string) => void = () => {};
  onCamera: () => void = () => {};
  onRemovePhoto: () => void = () => {};
  onPublish: () => void = () => {};

  @Builder bodyField(kind: string) {
    TextArea({ placeholder: kind === '困惑' ? '写下想和同学聊的问题…' : '分享今天的一件小事…',
      text: kind === '困惑' ? this.questionBody : this.dailyBody }).id('post-body').fontSize(16)
      .fontColor(INK).backgroundColor(SURFACE).borderRadius(6).height(150).width('100%')
      .maxLength(500).enabled(!this.busy).onChange((value: string) => { this.onBody(kind, value); })
  }

  build() {
    Column({ space: 16 }) {
      Text('发布').fontSize(28).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')
      Text('以 ' + this.persona + ' 的身份发帖 · 仅保存到本机')
        .fontSize(14).fontColor(MUTED).lineHeight(22).width('100%')
      Row({ space: 8 }) {
        FormChoice({ label: '困惑', selected: this.kind === '困惑', group: this.group,
          onSelect: () => { this.onKind('困惑'); } })
        FormChoice({ label: '日常', selected: this.kind === '日常', group: this.group,
          onSelect: () => { this.onKind('日常'); } })
      }.width('100%')
      if (this.kind === '困惑') {
        Text('选择话题').fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK).width('100%')
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(TOPICS, (topic: string) => {
            FormChoice({ label: topic, selected: this.topic === topic, group: this.group,
              onSelect: () => { this.onTopic(topic); } })
          }, (topic: string) => topic)
        }.width('100%')
        this.bodyField('困惑')
      } else {
        this.bodyField('日常')
      }
      if (this.photoUri !== '') {
        Row({ space: 14 }) {
          Image(this.photoUri).width(94).height(70).objectFit(ImageFit.Cover).borderRadius(8)
            .accessibilityText('帖子照片预览')
          Button('更换照片', { type: ButtonType.Normal }).fontSize(14).fontColor(PERSONA_COLORS[this.group].text)
            .height(44).padding(0).backgroundColor(Color.Transparent).enabled(!this.busy).onClick(this.onCamera)
          Button('移除照片', { type: ButtonType.Normal }).fontSize(14).fontColor(MUTED)
            .height(44).padding(0).backgroundColor(Color.Transparent).enabled(!this.busy).onClick(this.onRemovePhoto)
        }.width('100%')
      } else {
        Button('＋ 添加照片（选填）', { type: ButtonType.Normal }).id('post-add-photo')
          .fontSize(14).fontColor(PERSONA_COLORS[this.group].text).height(44).padding(0)
          .backgroundColor(Color.Transparent).enabled(!this.busy).onClick(this.onCamera)
      }
      if (this.message !== '') {
        FormMessage({ message: this.message, group: this.group })
      }
      Button(this.kind === '困惑' ? '发布困惑' : '发布日常', { type: ButtonType.Normal })
        .id('publish-post').fontSize(16).fontWeight(FontWeight.Medium).fontColor(ON_PRIMARY)
        .backgroundColor(PRIMARY).borderRadius(8).height(48).width('100%').enabled(!this.busy).onClick(this.onPublish)
    }.width('100%').alignItems(HorizontalAlign.Start)
  }
}
