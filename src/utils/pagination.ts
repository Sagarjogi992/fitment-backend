export function paginate(query: any, page = 1, limit = 20) {
  const offset = (page - 1) * limit;
  return query.limit(limit).offset(offset);
}
