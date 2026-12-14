import { FrameCallback, UIContext } from '@kit.ArkUI';

export const PAPER = $r('app.color.handbook_paper');
export const INK = $r('app.color.handbook_ink');
export const MUTED = $r('app.color.handbook_muted');
export const RULE = $r('app.color.handbook_rule');
export const SURFACE = $r('app.color.handbook_surface');
export const COVER = $r('app.color.handbook_cover');
export const PRIMARY = $r('app.color.handbook_primary');
export const ON_PRIMARY = $r('app.color.handbook_on_primary');
export const ERROR = $r('app.color.handbook_error');

export function canvasColor(context: UIContext, color: Resource): number {
  return context.getHostContext()!.resourceManager.getColorSync(color.id);
}

export class RepaintFrame extends FrameCallback {
  private paint: () => void;

  constructor(paint: () => void) {
    super();
    this.paint = paint;
  }

  onFrame(_time: number): void {
    this.paint();
  }
}

export interface PersonaColors {
  background: Resource;
  text: Resource;
  ripples: Resource;
}

export const PERSONA_COLORS: PersonaColors[] = [
  { background: $r('app.color.handbook_tag_purple_background'), text: $r('app.color.handbook_tag_purple_text'),
    ripples: $r('app.color.handbook_ripples_purple') },
  { background: $r('app.color.handbook_tag_green_background'), text: $r('app.color.handbook_tag_green_text'),
    ripples: $r('app.color.handbook_ripples_green') },
  { background: $r('app.color.handbook_tag_blue_background'), text: $r('app.color.handbook_tag_blue_text'),
    ripples: $r('app.color.handbook_ripples_blue') },
  { background: $r('app.color.handbook_tag_yellow_background'), text: $r('app.color.handbook_tag_yellow_text'),
    ripples: $r('app.color.handbook_ripples_yellow') },
];
