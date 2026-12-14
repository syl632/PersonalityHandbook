import { ERROR, MUTED, PERSONA_COLORS } from '../theme/Palette';
import { PersonaGroup } from '../model/Handbook';

@Component
export struct FormChoice {
  @Prop label: string = '';
  @Prop selected: boolean = false;
  @Prop group: PersonaGroup = PersonaGroup.Green;
  onSelect: () => void = () => {};

  build() {
    Button(this.label + (this.selected ? ' ✓' : ''), { type: ButtonType.Normal }).fontSize(14)
      .fontWeight(this.selected ? FontWeight.Bold : FontWeight.Regular)
      .fontColor(this.selected ? PERSONA_COLORS[this.group].text : MUTED)
      .backgroundColor(this.selected ? PERSONA_COLORS[this.group].background : Color.Transparent)
      .borderRadius(6).height(44).padding({ left: 10, right: 10 })
      .accessibilityText(this.label + (this.selected ? '，已选中' : '')).onClick(this.onSelect)
  }
}

@Component
export struct FormMessage {
  @Prop message: string = '';
  @Prop group: PersonaGroup = PersonaGroup.Green;

  build() {
    if (this.message !== '') {
      Text(this.message).fontSize(14).lineHeight(22).width('100%')
        .fontColor(this.message.endsWith('已保存。') ? PERSONA_COLORS[this.group].text : ERROR)
    }
  }
}
