/* What the API shows of each record. Passwords and other people's emails never leave here. */

export const toDeveloper = (user) => ({
  id: user.id,
  name: user.name,
  bio: user.bio,
  skills: user.skills,
  github: user.github,
  linkedin: user.linkedin,
  twitter: user.twitter,
  website: user.website,
  image: user.image,
});

export const toAccount = (user) => ({ ...toDeveloper(user), email: user.email });

const includesId = (ids, id) => Boolean(id) && ids.some((item) => item.equals(id));

/** Adds whether the viewer follows this developer. */
export const toDeveloperFor = (viewer) => (user) => ({
  ...toDeveloper(user),
  isFollowing: viewer ? includesId(viewer.following, user._id) : false,
});

const findVote = (project, viewer) => {
  if (includesId(project.upvotes, viewer?._id)) return 'up';
  if (includesId(project.downvotes, viewer?._id)) return 'down';
  return null;
};

/** Expects the developer to be populated. */
export const toProjectFor = (viewer) => (project) => ({
  id: project.id,
  name: project.name,
  about: project.about,
  codeUrl: project.codeUrl,
  liveUrl: project.liveUrl,
  techStacksUsed: project.techStacksUsed,
  image: project.image,
  developer: project.developer && { id: project.developer.id, name: project.developer.name },
  upvotes: project.upvotes.length,
  downvotes: project.downvotes.length,
  myVote: findVote(project, viewer),
});
