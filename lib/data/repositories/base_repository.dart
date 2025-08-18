abstract class BaseRepository<T> {
  Future<T?> getById(String id);
  Future<List<T>> getAll();
  Future<void> create(T entity);
  Future<void> update(String id, T entity);
  Future<void> delete(String id);
}
