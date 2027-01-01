/** How many recent or matching items a list shows. */
export const PAGE_SIZE = 20;

export const withDeveloper = (query) => query.populate('developer', 'name');
