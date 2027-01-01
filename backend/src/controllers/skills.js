import { Skill } from '../models/skill.js';
import { HttpError } from '../middleware/errors.js';

export const listSkills = async (req, res) => {
  const skills = await Skill.find().sort({ name: 1 });
  res.json(skills.map((skill) => skill.name));
};

export const addSkill = async (req, res) => {
  try {
    const skill = await Skill.create({ name: req.valid.name, addedBy: req.user._id });
    res.status(201).json({ name: skill.name });
  } catch (error) {
    if (error.code === 11000) throw new HttpError(409, 'This skill is already listed');
    throw error;
  }
};
