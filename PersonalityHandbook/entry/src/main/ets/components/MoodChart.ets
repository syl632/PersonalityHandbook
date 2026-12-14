import { MOODS, MOOD_ICONS } from '../data/Content';
import { DayPoint, PersonaGroup } from '../model/Handbook';
import { MUTED, PAPER, PERSONA_COLORS, RULE, RepaintFrame, canvasColor } from '../theme/Palette';

const PLOT_HEIGHT = 126;
const AXIS_INSET = 12;
const DATE_HEIGHT = 32;

@Component
export struct MoodChart {
  @Prop @Watch('paint') points: DayPoint[] = [];
  @Prop @Watch('paint') selectedDay: string = '';
  @Prop @Watch('paint') group: PersonaGroup = PersonaGroup.Green;
  onSelect: (day: string) => void = () => {};
  @StorageProp('appearanceRevision') @Watch('repaint') appearanceRevision: number = 0;
  private canvas: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private ready: boolean = false;

  private repaint(): void {
    this.getUIContext().postFrameCallback(new RepaintFrame(() => { this.paint(); }));
  }

  private paintArea(rows: (number | undefined)[], stride: number, bottom: number, color: number): void {
    const rgb = `${(color >>> 16) & 255}, ${(color >>> 8) & 255}, ${color & 255}`;
    let end = 0;
    while (end < rows.length) {
      const start = end;
      let top = bottom;
      while (end < rows.length) {
        const y = rows[end];
        if (y === undefined) break;
        top = Math.min(top, y);
        end++;
      }
      if (end - start > 1) {
        const gradient = this.canvas.createLinearGradient(0, top, 0, bottom);
        gradient.addColorStop(0, `rgba(${rgb}, 0.17)`);
        gradient.addColorStop(1, `rgba(${rgb}, 0)`);
        this.canvas.fillStyle = gradient;
        this.canvas.beginPath();
        this.canvas.moveTo((start + 0.5) * stride, bottom);
        for (let index = start; index < end; index++) {
          this.canvas.lineTo((index + 0.5) * stride, rows[index] as number);
        }
        this.canvas.lineTo((end - 0.5) * stride, bottom);
        this.canvas.closePath();
        this.canvas.fill();
      }
      end++;
    }
  }

  private paint(): void {
    if (!this.ready || this.canvas.width <= 0 || this.points.length === 0) return;
    const width = this.canvas.width;
    const height = this.canvas.height;
    const stride = width / this.points.length;
    const rowHeight = (height - 2 * AXIS_INSET) / (MOODS.length - 1);
    const context = this.getUIContext();
    const personaColor = canvasColor(context, PERSONA_COLORS[this.group].text);
    const paperColor = canvasColor(context, PAPER);
    const rows = this.points.map(point => point.entry === undefined ? undefined : AXIS_INSET + point.entry.mood * rowHeight);
    this.canvas.clearRect(0, 0, width, height);
    this.paintArea(rows, stride, height, personaColor);

    this.canvas.lineWidth = 1;
    this.canvas.strokeStyle = canvasColor(context, RULE);
    this.canvas.setLineDash([3, 4]);
    this.canvas.beginPath();
    for (let row = 0; row < MOODS.length; row++) {
      const y = AXIS_INSET + row * rowHeight;
      this.canvas.moveTo(0, y);
      this.canvas.lineTo(width, y);
    }
    this.canvas.stroke();
    this.canvas.setLineDash([]);

    const selectedIndex = this.points.findIndex(point => point.key === this.selectedDay);
    if (selectedIndex >= 0) {
      const x = (selectedIndex + 0.5) * stride;
      this.canvas.strokeStyle = canvasColor(context, PERSONA_COLORS[this.group].background);
      this.canvas.beginPath();
      this.canvas.moveTo(x, 0);
      this.canvas.lineTo(x, height);
      this.canvas.stroke();
    }

    this.canvas.lineWidth = 2;
    this.canvas.strokeStyle = personaColor;
    this.canvas.beginPath();
    for (let index = 0; index < rows.length; index++) {
      const y = rows[index];
      if (y === undefined) continue;
      const x = (index + 0.5) * stride;
      if (index === 0 || rows[index - 1] === undefined) {
        this.canvas.moveTo(x, y);
      } else {
        this.canvas.lineTo(x, y);
      }
    }
    this.canvas.stroke();

    this.points.forEach((point, index) => {
      const y = rows[index];
      if (y === undefined) return;
      const x = (index + 0.5) * stride;
      const selected = point.key === this.selectedDay;
      this.canvas.beginPath();
      this.canvas.fillStyle = paperColor;
      this.canvas.arc(x, y, selected ? 9 : 5.5, 0, 2 * Math.PI);
      this.canvas.fill();
      if (selected) {
        this.canvas.beginPath();
        this.canvas.lineWidth = 1.5;
        this.canvas.strokeStyle = personaColor;
        this.canvas.arc(x, y, 8, 0, 2 * Math.PI);
        this.canvas.stroke();
      }
      this.canvas.beginPath();
      this.canvas.fillStyle = personaColor;
      this.canvas.arc(x, y, selected ? 4.5 : 3.5, 0, 2 * Math.PI);
      this.canvas.fill();
    });
  }

  build() {
    Row({ space: 8 }) {
      Column() {
        ForEach(MOOD_ICONS, (icon: Resource, index: number) => {
          Image(icon).width(17).height(17).objectFit(ImageFit.Contain).fillColor(MUTED)
            .accessibilityText(MOODS[index])
        }, (_icon: Resource, index: number) => index.toString())
      }.width(20).height(PLOT_HEIGHT).justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: AXIS_INSET - 8.5, bottom: AXIS_INSET - 8.5 })

      Stack({ alignContent: Alignment.TopStart }) {
        Canvas(this.canvas).width('100%').height(PLOT_HEIGHT).hitTestBehavior(HitTestMode.None)
          .accessibilityLevel('no')
          .onReady(() => { this.ready = true; this.paint(); })
          .onAreaChange(() => { this.paint(); })
        Row() {
          ForEach(this.points, (point: DayPoint) => {
            if (point.entry !== undefined) {
              Button({ type: ButtonType.Normal, stateEffect: false }) {
                Column() {
                  Blank().height(PLOT_HEIGHT)
                  Text(point.label).fontSize(11).height(DATE_HEIGHT)
                    .fontColor(point.key === this.selectedDay ? PERSONA_COLORS[this.group].text : MUTED)
                    .fontWeight(point.key === this.selectedDay ? FontWeight.Bold : FontWeight.Medium)
                }.width('100%')
              }.id('mood-point-' + point.key).layoutWeight(1).height(PLOT_HEIGHT + DATE_HEIGHT)
                .padding(0).backgroundColor(Color.Transparent)
                .accessibilityText(point.label + '，' + MOODS[point.entry.mood] + '，查看打卡记录')
                .onClick(() => { this.onSelect(point.key); })
            } else {
              Column() {
                Blank().height(PLOT_HEIGHT)
                Text(point.label).fontSize(11).fontColor(MUTED).height(DATE_HEIGHT)
              }.layoutWeight(1)
            }
          }, (point: DayPoint) => point.key + ':' + (point.entry?.mood ?? -1).toString())
        }.width('100%')
      }.layoutWeight(1).height(PLOT_HEIGHT + DATE_HEIGHT)
    }.width('100%').alignItems(VerticalAlign.Top)
  }
}
