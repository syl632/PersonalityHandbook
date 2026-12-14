import { PersonaGroup } from '../model/Handbook';
import { PERSONA_COLORS, RepaintFrame, canvasColor } from '../theme/Palette';

@Component
export struct CoverRipples {
  @Prop @Watch('repaint') group: PersonaGroup = PersonaGroup.Green;
  @StorageProp('appearanceRevision') @Watch('repaint') appearanceRevision: number = 0;
  private canvas: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));

  private repaint(): void {
    this.getUIContext().postFrameCallback(new RepaintFrame(() => { this.paint(); }));
  }

  private paint(): void {
    const width = this.canvas.width;
    const height = this.canvas.height;
    if (width <= 0 || height <= 0) return;
    this.canvas.clearRect(0, 0, width, height);
    this.canvas.strokeStyle = canvasColor(this.getUIContext(), PERSONA_COLORS[this.group].ripples);
    this.canvas.lineWidth = 1;
    for (let ring = 0; ring < 7; ring++) {
      const radiusX = 10 + ring * 12;
      const radiusY = 3 + ring * 4;
      this.canvas.beginPath();
      for (let step = 0; step <= 48; step++) {
        const angle = 2 * Math.PI * step / 48;
        const drift = Math.sin(3 * angle + ring * 0.55) * (1 + ring * 0.42);
        const x = width * 0.57 + Math.cos(angle) * (radiusX + drift);
        const y = height * 0.50 + Math.sin(angle) * (radiusY + drift * 0.55) + Math.cos(angle) * radiusX * 0.16;
        if (step === 0) this.canvas.moveTo(x, y);
        else this.canvas.lineTo(x, y);
      }
      this.canvas.stroke();
    }
  }

  build() {
    Canvas(this.canvas).width(112).height(70)
      .onReady(() => { this.paint(); })
      .onAreaChange(() => { this.paint(); })
      .accessibilityLevel('no')
  }
}
