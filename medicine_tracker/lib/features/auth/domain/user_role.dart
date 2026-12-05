/// Роль користувача в застосунку (вибирається один раз після реєстрації).
enum UserRole {
  patient('Літня людина', 'Я приймаю ліки'),
  caregiver('Родич / опікун', 'Я піклуюся про близьку людину');

  const UserRole(this.title, this.description);

  /// Назва ролі для відображення в інтерфейсі.
  final String title;

  /// Короткий опис для кнопки вибору ролі.
  final String description;

  /// Повертає роль за значенням, збереженим у базі даних (`role.name`),
  /// або `null`, якщо роль ще не вибрано чи значення невідоме.
  static UserRole? fromName(String? name) {
    for (final role in UserRole.values) {
      if (role.name == name) {
        return role;
      }
    }
    return null;
  }
}
