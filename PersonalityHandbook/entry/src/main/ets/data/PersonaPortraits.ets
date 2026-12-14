// Team-provided character illustrations, mapped to their personality types.
interface PersonaPortrait {
  type: string;
  image: Resource;
}

const PORTRAITS: PersonaPortrait[] = [
  { type: 'INFJ', image: $r('app.media.persona_infj') },
  { type: 'INFP', image: $r('app.media.persona_infp') },
  { type: 'ENFJ', image: $r('app.media.persona_enfj') },
  { type: 'ENFP', image: $r('app.media.persona_enfp') },
  { type: 'INTJ', image: $r('app.media.persona_intj') },
  { type: 'INTP', image: $r('app.media.persona_intp') },
  { type: 'ENTJ', image: $r('app.media.persona_entj') },
  { type: 'ENTP', image: $r('app.media.persona_entp') },
  { type: 'ISFJ', image: $r('app.media.persona_isfj') },
  { type: 'ISFP', image: $r('app.media.persona_isfp') },
  { type: 'ISTJ', image: $r('app.media.persona_istj') },
  { type: 'ISTP', image: $r('app.media.persona_istp') },
  { type: 'ESFJ', image: $r('app.media.persona_esfj') },
  { type: 'ESFP', image: $r('app.media.persona_esfp') },
  { type: 'ESTJ', image: $r('app.media.persona_estj') },
  { type: 'ESTP', image: $r('app.media.persona_estp') }
];

export function personaPortrait(type: string): Resource {
  return PORTRAITS.find(item => item.type === type)?.image ?? PORTRAITS[0].image;
}
