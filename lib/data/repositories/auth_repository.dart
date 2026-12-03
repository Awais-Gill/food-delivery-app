import 'package:food_delivery_app/app/global_cubits.dart';
import 'package:food_delivery_app/data/models/user_model.dart';

class _DummyAccount {
  final String email;
  final String password;
  final UserModel user;

  const _DummyAccount({
    required this.email,
    required this.password,
    required this.user,
  });
}

class AuthRepository {
  const AuthRepository();

  static final List<_DummyAccount> _dummyAccounts = [
    _DummyAccount(
      email: 'admin@foodapp.de',
      password: '123456',
      user: UserModel(
        id: 'u_admin_1',
        name: 'Store Admin',
        email: 'admin@foodapp.de',
        role: UserRole.admin,
      ),
    ),
    _DummyAccount(
      email: 'customer@foodapp.de',
      password: '123456',
      user: UserModel(
        id: 'u_cust_1',
        name: 'Demo Customer',
        email: 'customer@foodapp.de',
        role: UserRole.customer,
      ),
    ),
    _DummyAccount(
      email: 'demo@foodapp.de',
      password: '123456',
      user: UserModel(
        id: 'u_cust_2',
        name: 'Guest Customer',
        email: 'demo@foodapp.de',
        role: UserRole.customer,
      ),
    ),
  ];

  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();

    for (final account in _dummyAccounts) {
      if (account.email == normalizedEmail &&
          account.password == trimmedPassword) {
        return account.user;
      }
    }

    throw Exception('Invalid email or password');
  }

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final cleanName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPassword = password.trim();

    if (cleanName.isEmpty || normalizedEmail.isEmpty || trimmedPassword.length < 6) {
      throw Exception('Please provide valid account details');
    }

    final alreadyExists = _dummyAccounts.any(
      (account) => account.email == normalizedEmail,
    );
    if (alreadyExists) {
      throw Exception('An account with this email already exists');
    }

    final newUser = UserModel(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      email: normalizedEmail,
      role: UserRole.customer,
    );

    _dummyAccounts.add(
      _DummyAccount(
        email: normalizedEmail,
        password: trimmedPassword,
        user: newUser,
      ),
    );

    return newUser;
  }
}