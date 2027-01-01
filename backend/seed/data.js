/* Made-up people and projects for local use. The pictures in images/ are drawn, not photos. */

export const DEMO_PASSWORD = 'demo-pass-123';
export const DEMO_EMAIL_DOMAIN = 'demo.developerz.test';

export const developers = [
  {
    key: 'asha',
    name: 'Asha Menon',
    bio: 'Mobile developer who likes offline-first apps and long walks.',
    skills: ['Flutter', 'Dart', 'Node.js', 'SQLite'],
    picture: 'avatar-1.jpg',
    follows: ['rohan', 'meera'],
  },
  {
    key: 'rohan',
    name: 'Rohan Das',
    bio: 'Backend engineer. Queues, caches and boring databases.',
    skills: ['Go', 'PostgreSQL', 'Redis', 'Docker'],
    picture: 'avatar-3.jpg',
    follows: ['asha', 'kabir'],
  },
  {
    key: 'meera',
    name: 'Meera Iyer',
    bio: 'Full-stack developer building small tools for readers.',
    skills: ['TypeScript', 'Next.js', 'PostgreSQL'],
    picture: 'avatar-2.jpg',
    follows: ['asha', 'rohan', 'tara'],
  },
  {
    key: 'kabir',
    name: 'Kabir Anand',
    bio: 'Writes Rust on weekdays and maps on weekends.',
    skills: ['Rust', 'Python', 'Django'],
    picture: 'avatar-4.jpg',
    follows: ['rohan'],
  },
  {
    key: 'tara',
    name: 'Tara Bose',
    bio: 'Learning mobile development, one small app at a time.',
    skills: ['Flutter', 'Figma'],
    picture: null,
    follows: ['asha'],
  },
];

export const projects = [
  {
    name: 'Trailmix',
    about:
      'A hiking log that works without a signal. Record a route, add notes along the way and sync when you are back online.',
    techStacksUsed: ['Flutter', 'Dart', 'SQLite'],
    picture: 'trailmix.jpg',
    developer: 'asha',
    upvotes: ['rohan', 'meera', 'kabir', 'tara'],
    downvotes: [],
  },
  {
    name: 'Ledgerly',
    about:
      'Split shared costs with friends or flatmates. It works out the fewest payments needed to settle up.',
    techStacksUsed: ['Flutter', 'Node.js', 'MongoDB'],
    picture: 'ledgerly.jpg',
    developer: 'asha',
    upvotes: ['meera', 'tara'],
    downvotes: ['kabir'],
  },
  {
    name: 'Queuebird',
    about:
      'A dashboard for background jobs. See what is waiting, what failed and why, and retry jobs in groups.',
    techStacksUsed: ['Go', 'Redis', 'React'],
    picture: 'queuebird.jpg',
    developer: 'rohan',
    upvotes: ['asha', 'kabir', 'meera'],
    downvotes: [],
  },
  {
    name: 'Pagewise',
    about: 'Track what you read, keep notes by chapter and set a pace that suits you.',
    techStacksUsed: ['Next.js', 'TypeScript', 'PostgreSQL'],
    picture: 'pagewise.jpg',
    developer: 'meera',
    upvotes: ['asha', 'tara'],
    downvotes: [],
  },
  {
    name: 'Lintbox',
    about:
      'One command that runs the same code checks for everyone on a team, with the rules kept in a single file.',
    techStacksUsed: ['Rust'],
    picture: 'lintbox.jpg',
    developer: 'kabir',
    upvotes: ['rohan'],
    downvotes: ['meera'],
  },
  {
    name: 'Mapmint',
    about: 'Design a map style in the browser and export it for web and mobile apps.',
    techStacksUsed: ['Python', 'Django', 'PostGIS'],
    picture: 'mapmint.jpg',
    developer: 'kabir',
    upvotes: ['asha', 'rohan', 'tara'],
    downvotes: [],
  },
  {
    name: 'Tempo',
    about: 'A focus timer without streaks or nagging. Start it, work, take a break.',
    techStacksUsed: ['Flutter', 'Figma'],
    picture: 'tempo.jpg',
    developer: 'tara',
    upvotes: ['asha'],
    downvotes: [],
  },
];
