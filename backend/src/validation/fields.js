import { z } from 'zod';

export const text = (label, max) =>
  z
    .string(`${label} is required`)
    .trim()
    .min(1, `${label} is required`)
    .max(max, `${label} must be ${max} characters or fewer`);

export const optionalText = (label, max) =>
  z.string().trim().max(max, `${label} must be ${max} characters or fewer`);

/** An empty value or a web address. Other schemes, such as javascript:, are refused. */
export const link = (label) =>
  optionalText(label, 300).refine((value) => {
    if (value === '') return true;
    return URL.canParse(value) && ['http:', 'https:'].includes(new URL(value).protocol);
  }, `${label} must be a full web address, such as https://example.com`);

const parseList = (value) => {
  if (typeof value !== 'string') return value;
  try {
    return JSON.parse(value);
  } catch {
    return value;
  }
};

const withoutRepeats = (tags) => [
  ...new Map(tags.map((tag) => [tag.toLowerCase(), tag])).values(),
];

/** A list of short labels. A multipart form sends it as JSON text. */
export const tags = (label) =>
  z.preprocess(
    parseList,
    z
      .array(text('Each item', 30), `${label} must be a list`)
      .max(15, `${label} can have up to 15 items`)
      .transform(withoutRepeats),
  );
