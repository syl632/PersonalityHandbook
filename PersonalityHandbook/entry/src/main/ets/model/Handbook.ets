export enum PersonaGroup {
  Purple,
  Green,
  Blue,
  Yellow
}

export interface Persona {
  type: string;
  title: string;
  back: string;
  tags: string[];
  emoji: string;
  group: PersonaGroup;
  tasks: string[];
}

export interface Reply {
  persona: string;
  body: string;
}

export interface PostComment extends Reply {
  id: string;
  postId: string;
  replyTo?: string;
}

export interface Post {
  id: string;
  persona: string;
  topic: string;
  body: string;
  replies: Reply[];
  own: boolean;
  initialLikes?: number;
  initialFavorites?: number;
  kind?: string;
  photoName?: string;
}

export interface CheckIn {
  day: string;
  persona: string;
  task: string;
  mood: number;
  done: boolean;
  note: string;
  photoName?: string;
}

export interface Notebook {
  persona: string;
  posts: Post[];
  favorites: string[];
  checkIns: CheckIn[];
  comments?: PostComment[];
  likes?: string[];
  customTask?: DailyTask;
}

export interface DailyTask {
  day: string;
  text: string;
}

export function emptyNotebook(): Notebook {
  return { persona: '', posts: [], favorites: [], checkIns: [] };
}

export function dayKey(date: Date): string {
  const month = (date.getMonth() + 1).toString().padStart(2, '0');
  const day = date.getDate().toString().padStart(2, '0');
  return `${date.getFullYear()}-${month}-${day}`;
}

export interface DayPoint {
  key: string;
  label: string;
  entry: CheckIn | undefined;
}

export function recentDays(today: Date, entries: CheckIn[]): DayPoint[] {
  const byDay = new Map<string, CheckIn>();
  for (const entry of entries) {
    if (!byDay.has(entry.day)) byDay.set(entry.day, entry);
  }
  const points: DayPoint[] = [];
  for (let ago = 6; ago >= 0; ago--) {
    const date = new Date(today.getFullYear(), today.getMonth(), today.getDate() - ago);
    const key = dayKey(date);
    points.push({
      key: key,
      label: ago === 0 ? '今天' : (date.getMonth() + 1).toString() + '.' + date.getDate().toString(),
      entry: byDay.get(key)
    });
  }
  return points;
}

export function taskFor(persona: Persona, date: Date): string {
  if (persona.tasks.length === 0) return '';
  let seed = Number(dayKey(date).replace(/-/g, ''));
  seed = Math.imul(seed ^ (seed >>> 16), 0x45d9f3b);
  seed = Math.imul(seed ^ (seed >>> 16), 0x45d9f3b);
  return persona.tasks[(seed >>> 0) % persona.tasks.length];
}
