import { Persona, PersonaGroup, Post } from '../model/Handbook';

export const PERSONAS: Persona[] = [
  { type: "INFJ", title: "提倡者", emoji: "🔮", group: PersonaGroup.Green,
    back: "“裹着棉花糖的钢板——最温柔的注视里，往往藏着最冷酷的审判”", tags: ["追求意义", "可靠", "洞察共情"],
    tasks: [
      "拒绝一个不想去的局",
      "对信任的人说出一次：“我现在需要你的安慰。”",
      "给自己买一束花，或者独处1小时做完全不社交的事"
    ] },
  { type: "INFP", title: "调停者", emoji: "🦋", group: PersonaGroup.Green,
    back: "“对全人类怀有浩瀚的悲悯，但常常处理不好具体的自己”", tags: ["同理心", "理想主义", "温柔细腻"],
    tasks: [
      "拒绝一次“不好意思拒绝”的请求",
      "吃一次你很想吃但朋友不喜欢的餐厅，哪怕自己去",
      "遇到不喜欢的玩笑不必赔笑，可以直接走开"
    ] },
  { type: "INTJ", title: "建筑师", emoji: "📐", group: PersonaGroup.Purple,
    back: "“在绝对理性的世界里，容易忽略人性和情感的不可预测性”", tags: ["战略思维", "高效", "目标驱动"],
    tasks: [
      "看一部没有任何逻辑的爆米花喜剧，允许自己笑出声",
      "在群聊里发一个单纯搞笑、没有信息量的表情包",
      "允许自己今天有半天“毫无计划”"
    ] },
  { type: "INTP", title: "逻辑学家", emoji: "🧪", group: PersonaGroup.Purple,
    back: "“逻辑先行，情绪靠边站；拆解世界的刀，偶尔也会割伤与人的连线”", tags: ["理性", "创造力", "独立思考"],
    tasks: [
      "纯粹当一个倾听者，听完朋友的抱怨",
      "清理你的电脑桌面或书桌，给大脑腾点空间",
      "今天不反驳任何人（哪怕你觉得他逻辑漏洞百出）"
    ] },
  { type: "ENFJ", title: "主人公", emoji: "🤝", group: PersonaGroup.Green,
    back: "“总想为所有人的情绪兜底，但可能在无意中越过了他人的边界”", tags: ["责任心", "感召力强", "正义感"],
    tasks: [
      "看到群聊冷场，忍住不去救场",
      "一个人去吃顿好的",
      "接受别人的夸奖只说“谢谢”，不要再说“没有没有”"
    ] },
  { type: "ENFP", title: "竞选者", emoji: "🎈", group: PersonaGroup.Green,
    back: "“给世界发了一万个灵感信号，却很少在一个频道里长久停留”", tags: ["热情自由", "想象力", "快乐小狗"],
    tasks: [
      "专注做一件事，手机静音",
      "别人说话时，哪怕你觉得无聊，也忍住不插嘴、不转移话题",
      "把明天要做的 3 件事写在便签上，贴在显眼的地方"
    ] },
  { type: "ENTJ", title: "指挥官", emoji: "🎖️", group: PersonaGroup.Purple,
    back: "“自信和傲慢之间只隔着一层纸”", tags: ["果敢领导", "自信心", "执行力"],
    tasks: [
      "去玩一场不需要赢的游戏，享受单纯的快乐",
      "真诚地夸奖一个平时看起来“效率不高”的人",
      "在别人倾诉烦恼时，只提供拥抱和倾听"
    ] },
  { type: "ENTP", title: "辩论家", emoji: "🎙️", group: PersonaGroup.Purple,
    back: "“思辨的边界一旦踩空，就滑向抬杠与自恋”", tags: ["思维敏捷", "乐于挑战", "应变自如"],
    tasks: [
      "遇到不同意的观点，忍住不反驳",
      "把一个搁置很久的计划“落地”一次，哪怕做得很难看",
      "把手机静音一段时间，专注完成一件答应过别人的小事"
    ] },
  { type: "ISFJ", title: "守卫者", emoji: "🧸", group: PersonaGroup.Blue,
    back: "“有时可以放下过度付出的自我感动，先照顾好自己”", tags: ["忠诚守护", "耐心细致", "谦逊"],
    tasks: [
      "给自己买一件好看、喜欢但不是很实用的东西",
      "不主动去调解其他两个人之间的矛盾，让他们自己解决",
      "在备忘录里写下两件“今天我做得很棒”的事"
    ] },
  { type: "ISFP", title: "探险家", emoji: "🎨", group: PersonaGroup.Yellow,
    back: "“面对冲突倾向于向内回避，长期的隐忍压抑可能会在某一刻突然失控”", tags: ["审美敏锐", "活在当下", "温和随性"],
    tasks: [
      "在小组讨论中，主动把你的真实想法说出来",
      "当朋友问你意见时，今天不说“随便”或“都好”，明确说出你的偏好",
      "主动去面对一件让你稍微有点头疼的人际问题"
    ] },
  { type: "ISTJ", title: "物流师", emoji: "🗒️", group: PersonaGroup.Blue,
    back: "“人生不是一张严丝合缝的表格，偶尔脱轨的计划会感到失控的焦虑”", tags: ["踏实可靠", "恪守秩序", "注重事实"],
    tasks: [
      "今天选一条平时没走过的路，哪怕绕远",
      "在食堂点一个你从来没吃过的菜",
      "去超市买东西，今天不列清单，凭直觉想买什么买什么"
    ] },
  { type: "ISTP", title: "鉴赏家", emoji: "⚒️", group: PersonaGroup.Yellow,
    back: "“能修好现实里的一切，却经常对修补破碎的情感束手无策”", tags: ["冷静观察", "行动派", "直率公平"],
    tasks: [
      "给一个朋友认真回复一段关心的话",
      "朋友抱怨时，今天不要说“这有啥的”或直接给方案，陪着说一句“确实太烦了”",
      "对亲近的人说一次“谢谢你帮我”"
    ] },
  { type: "ESFJ", title: "执政官", emoji: "🎂", group: PersonaGroup.Blue,
    back: "“渴求外界的掌声，常常把自己活成别人期待的倒影”", tags: ["热心肠", "乐于联结", "亲和热忱"],
    tasks: [
      "遇到不喜欢的聚会，今天直接推掉",
      "今天一个人去看场电影或逛个街",
      "发一条只记录自己生活的朋友圈，发了之后就不看手机，不盯着点赞"
    ] },
  { type: "ESFP", title: "表演者", emoji: "💃", group: PersonaGroup.Yellow,
    back: "“极度追求外界的欢呼和即时的多巴胺，却容易让长期规划在枯燥中搁浅”", tags: ["热情", "体验派", "快乐源泉"],
    tasks: [
      "拿出 10 分钟，把你最近的开销记个账，或者看看饭卡余额",
      "今天把想买的东西在购物车里放过夜",
      "整理书桌或电脑桌面"
    ] },
  { type: "ESTJ", title: "总经理", emoji: "📁", group: PersonaGroup.Blue,
    back: "“为了精准按时抵达终点，有时会拒绝绕路看风景的快乐”", tags: ["务实干练", "创造秩序", "执行力"],
    tasks: [
      "小组讨论时，今天忍住不抢着当 leader",
      "别人请你做一个决定时，今天说一次“你定”",
      "参加一次没有目标的闲逛或闲聊"
    ] },
  { type: "ESTP", title: "企业家", emoji: "🏄", group: PersonaGroup.Yellow,
    back: "“把生活当成一场极限运动，但容易忽略失控的代价”", tags: ["行动力", "风险偏好", "精力充沛"],
    tasks: [
      "买东西时，把想买的放进购物车，等 24 小时再看要不要付款",
      "遇到不爽的事情，今天先深呼吸 3 秒，再开口说话",
      "把下周要交的作业，今天先完成个大纲或开头"
    ] },
];

export const PERSONALITY_NOTE: string[] = [
  "MBTI 仅是对人格倾向的一种理论概括，无法涵盖人性的复杂全貌。人的情绪和性格会随环境与阅历不断流动，定义是落后于人的。",
  "它真正的价值，在于帮你更好地理解自我与他人，从而为沟通和决策提供参考，实现包容与自由。在这里，不同人格的建议只是基于他们独特视角的善意提醒，而非绝对真理。",
  "请记住，MBTI只是参考工具，而你永远是一个无法被任何标签定义的、鲜活而独特的个体。"
];

export const MOODS: string[] = ['很好', '一般', '有点累', '很崩溃'];
export const MOOD_ICONS: Resource[] = [
  $r('app.media.mood_happy'),
  $r('app.media.mood_neutral'),
  $r('app.media.mood_tired'),
  $r('app.media.mood_overwhelmed')
];
export const TOPICS: string[] = ['社交', '内耗', '学业', '日常'];

export const SAMPLE_POSTS: Post[] = [
  { id: 'sample-1', persona: 'INFJ', topic: '社交', body: '聚会结束后总想一个人待会儿。和朋友相处很开心，但回到寝室只想安静一会儿。',
    own: false, initialLikes: 18, initialFavorites: 5, replies: [
      { persona: 'INFP', body: '我喜欢在回寝室的路上戴着耳机走一小段，给自己一点缓冲。' },
      { persona: 'ESTP', body: '我会提前和朋友说我几点要回去，玩的时候就不用一直想着什么时候走。' }
    ] },
  { id: 'sample-2', persona: 'ENTP', topic: '学业', body: '怎么拒绝临时加进来的小组任务？我怕一开口就像在推卸责任。',
    own: false, initialLikes: 12, initialFavorites: 4, replies: [
      { persona: 'ISTJ', body: '把你已经接下的任务和能交付的时间说清楚，再和组员一起调整分工。' }
    ] },
  { id: 'sample-3', persona: 'INFP', topic: '日常', body: '开口求助前，我总要想很久。你们是怎么迈出第一步的？',
    own: false, initialLikes: 9, initialFavorites: 3, replies: [
      { persona: 'ENFP', body: '我会先把想问的事缩成一个具体问题，再发给熟悉的同学。' }
    ] },
  { id: 'sample-daily-1', persona: 'INFJ', kind: '日常', topic: '日常',
    body: '晚课结束绕了半圈操场，耳机没电，就听着旁边打球的声音走回了宿舍。感觉这一天总算收了个尾。',
    own: false, initialLikes: 11, initialFavorites: 2, replies: [
      { persona: 'INFP', body: '晚一点的操场真的舒服，我下次也不戴耳机走一圈。' }
    ] },
  { id: 'sample-daily-2', persona: 'INFP', kind: '日常', topic: '日常',
    body: '食堂阿姨今天多给了我一勺番茄炒蛋。早八没吃早餐的人，在十二点被这勺蛋救活了。',
    own: false, initialLikes: 16, initialFavorites: 1, replies: [
      { persona: 'ENFP', body: '番茄炒蛋拌饭，早八之后的固定节目。' }
    ] },
  { id: 'sample-daily-3', persona: 'ENTP', kind: '日常', topic: '日常',
    body: '带着电脑去图书馆写报告，结果先和组员争了十分钟标题。最后用的还是第一版，但今晚居然写完了。',
    own: false, initialLikes: 7, initialFavorites: 0, replies: [] }
];

export const ABOUT: string = '人格生存手册是一个校园课程项目。人格卡是趣味设定。社区包含预置帖子和模拟互动数据，你的发帖、评论、点赞、收藏和打卡保存在当前设备。';

export interface ProjectCredit {
  name: string;
  role: string;
  contribution: string;
  github: string;
  email?: string;
}

export const PROJECT_CREDITS: ProjectCredit[] = [
  { name: '宋杨柳', role: '项目组长', github: 'syl632', email: '2123362768@qq.com',
    contribution: '版本评审与迭代建议、项目报告撰写、项目展示与答辩汇报' },
  { name: '康紫薇', role: '应用开发', github: 'vc-star', email: 'kangziwei873@gmail.com',
    contribution: '功能开发、工程集成与成品交付' },
  { name: '苗诗卉', role: '产品与视觉设计', github: 'Chrissiehhh', email: '1744634792@qq.com',
    contribution: '产品功能设计、交互设计与视觉设计' },
  { name: '佟思璇', role: '内容与测试', github: 'Snowball219', email: 'snowball_0730@qq.com',
    contribution: '文案整理、样例搜集与真机测试' }
];
