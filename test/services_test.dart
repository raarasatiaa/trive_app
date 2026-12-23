import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trive_app/models/category.dart';
import 'package:trive_app/models/city.dart';
import 'package:trive_app/models/destination.dart';
import 'package:trive_app/models/budget.dart';
import 'package:trive_app/models/expense.dart';
import 'package:trive_app/models/packing_item.dart';
import 'package:trive_app/services/api_exception.dart';
import 'package:trive_app/services/budget_service.dart';
import 'package:trive_app/services/category_service.dart';
import 'package:trive_app/services/city_service.dart';
import 'package:trive_app/services/auth_service.dart';
import 'package:trive_app/services/demo_store.dart';
import 'package:trive_app/services/destination_service.dart';
import 'package:trive_app/services/expense_service.dart';
import 'package:trive_app/services/packing_list_service.dart';
import 'package:trive_app/utils/constants.dart';

import 'fake_api.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppConstants.useDemoMode = false;
    DemoStore.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{
      'auth_token': 'mock-token',
    });
  });

  test(
    'DestinationService menjalankan list, detail, create, update, delete',
    () async {
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        final List<Destination> list =
            await DestinationService.getDestinations();
        expect(list, hasLength(2));
        expect(list.first.name, 'Pantai Kuta');
        expect(list.first.ticketPrice, 50000);

        final Destination detail = await DestinationService.getDestination(1);
        expect(detail.location, 'Badung, Bali');
        expect(detail.categoryId, 1);
        expect(detail.cityId, 1);

        await DestinationService.createDestination(
          const Destination(
            id: 0,
            name: 'Danau Toba',
            location: 'Sumatera Utara',
            ticketPrice: 25000,
            imageUrl: 'https://example.com/toba.jpg',
            description: 'Danau vulkanik.',
            categoryId: 1,
            cityId: 2,
          ),
        );
        expect(fake.destinations, hasLength(3));
        final Map<String, dynamic> created = fake.destinations.last;
        final int newId = created['id'] as int;
        expect(created['name'], 'Danau Toba');
        expect(created['ticket_price'], 25000);

        final http.Request postRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'POST',
        );
        expect(postRequest.url.path, '/api/destinations');
        expect(
          postRequest.headers['content-type'],
          startsWith('application/json'),
        );
        final Map<String, dynamic> postBody =
            jsonDecode(postRequest.body) as Map<String, dynamic>;
        expect(postBody.containsKey('id'), isFalse);
        expect(postBody['name'], 'Danau Toba');

        await DestinationService.updateDestination(
          Destination(
            id: newId,
            name: 'Danau Toba Baru',
            location: 'Sumatera Utara',
            ticketPrice: 30000,
            imageUrl: 'https://example.com/toba.jpg',
            description: 'Danau vulkanik terbesar.',
            categoryId: 1,
            cityId: 2,
          ),
        );
        expect(fake.destinations.last['name'], 'Danau Toba Baru');
        final http.Request putRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'PUT',
        );
        expect(putRequest.url.path, '/api/destinations/$newId');
        final Map<String, dynamic> putBody =
            jsonDecode(putRequest.body) as Map<String, dynamic>;
        expect(putBody.containsKey('id'), isFalse);

        await DestinationService.deleteDestination(newId);
        expect(
          fake.destinations.any(
            (Map<String, dynamic> item) => item['id'] == newId,
          ),
          isFalse,
        );
        final http.Request deleteRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'DELETE',
        );
        expect(deleteRequest.url.path, '/api/destinations/$newId');

        expect(
          fake.requests.every(
            (http.Request request) =>
                request.headers['authorization'] == 'Bearer mock-token',
          ),
          isTrue,
        );
      }, () => fake.client);
    },
  );

  test(
    'CategoryService menjalankan list, detail, create, update, delete',
    () async {
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        final List<Category> list = await CategoryService.getCategories();
        expect(list.map((Category item) => item.name), <String>[
          'Pantai',
          'Sejarah',
        ]);

        final Category detail = await CategoryService.getCategory(1);
        expect(detail.name, 'Pantai');
        expect(detail.description, 'Destinasi laut dan pesisir.');

        await CategoryService.createCategory(
          const Category(id: 0, name: 'Budaya', description: 'Wisata budaya.'),
        );
        final Map<String, dynamic> created = fake.categories.last;
        final int newId = created['id'] as int;
        expect(created['name'], 'Budaya');

        final http.Request postRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'POST',
        );
        expect(postRequest.url.path, '/api/categories');
        final Map<String, dynamic> postBody =
            jsonDecode(postRequest.body) as Map<String, dynamic>;
        expect(postBody.containsKey('id'), isFalse);

        await CategoryService.updateCategory(
          Category(
            id: newId,
            name: 'Budaya Lokal',
            description: 'Wisata budaya lokal.',
          ),
        );
        expect(fake.categories.last['name'], 'Budaya Lokal');
        final http.Request putRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'PUT',
        );
        expect(putRequest.url.path, '/api/categories/$newId');

        await CategoryService.deleteCategory(newId);
        expect(
          fake.categories.any(
            (Map<String, dynamic> item) => item['id'] == newId,
          ),
          isFalse,
        );
        expect(
          fake.requests.every(
            (http.Request request) =>
                request.headers['authorization'] == 'Bearer mock-token',
          ),
          isTrue,
        );
      }, () => fake.client);
    },
  );

  test(
    'CityService menjalankan list, detail, create, update, delete',
    () async {
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        final List<City> list = await CityService.getCities();
        expect(list, hasLength(2));
        expect(list.first.name, 'Badung');
        expect(list.first.province, 'Bali');

        final City detail = await CityService.getCity(2);
        expect(detail.name, 'Magelang');
        expect(detail.province, 'Jawa Tengah');

        await CityService.createCity(
          const City(id: 0, name: 'Denpasar', province: 'Bali'),
        );
        final Map<String, dynamic> created = fake.cities.last;
        final int newId = created['id'] as int;
        expect(created['name'], 'Denpasar');

        final http.Request postRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'POST',
        );
        expect(postRequest.url.path, '/api/cities');
        final Map<String, dynamic> postBody =
            jsonDecode(postRequest.body) as Map<String, dynamic>;
        expect(postBody.containsKey('id'), isFalse);

        await CityService.updateCity(
          City(id: newId, name: 'Kota Denpasar', province: 'Bali'),
        );
        expect(fake.cities.last['name'], 'Kota Denpasar');
        final http.Request putRequest = fake.requests.lastWhere(
          (http.Request request) => request.method == 'PUT',
        );
        expect(putRequest.url.path, '/api/cities/$newId');

        await CityService.deleteCity(newId);
        expect(
          fake.cities.any((Map<String, dynamic> item) => item['id'] == newId),
          isFalse,
        );
        expect(
          fake.requests.every(
            (http.Request request) =>
                request.headers['authorization'] == 'Bearer mock-token',
          ),
          isTrue,
        );
      }, () => fake.client);
    },
  );

  test(
    'resource perjalanan menjalankan CRUD dan mengirim Bearer token',
    () async {
      final FakeApi fake = FakeApi();

      await http.runWithClient(() async {
        final List<PackingItem> packingLists =
            await PackingListService.getPackingLists();
        expect(packingLists.single.itemName, 'Paspor');
        expect(packingLists.single.isPacked, isTrue);
        expect((await PackingListService.getPackingList(1)).quantity, 1);
        await PackingListService.createPackingList(
          const PackingItem(
            id: 0,
            itemName: 'Adaptor',
            quantity: 2,
            isPacked: false,
          ),
        );
        final PackingItem packing =
            (await PackingListService.getPackingLists()).last;
        await PackingListService.updatePackingList(
          PackingItem(
            id: packing.id,
            itemName: 'Adaptor universal',
            quantity: 1,
            isPacked: true,
          ),
        );
        expect(
          (await PackingListService.getPackingList(packing.id)).isPacked,
          isTrue,
        );
        await PackingListService.deletePackingList(packing.id);
        expect(
          fake.packingLists.any(
            (Map<String, dynamic> item) => item['id'] == packing.id,
          ),
          isFalse,
        );

        final List<Expense> expenses = await ExpenseService.getExpenses();
        expect(expenses.single.amount, 850000);
        expect((await ExpenseService.getExpense(1)).date, '2026-12-20');
        await ExpenseService.createExpense(
          const Expense(
            id: 0,
            title: 'Hotel',
            category: 'Akomodasi',
            amount: 1250000,
            date: '2026-12-22',
          ),
        );
        final Expense expense = (await ExpenseService.getExpenses()).last;
        await ExpenseService.updateExpense(
          Expense(
            id: expense.id,
            title: 'Hotel dua malam',
            category: expense.category,
            amount: expense.amount,
            date: expense.date,
          ),
        );
        expect(
          (await ExpenseService.getExpense(expense.id)).title,
          'Hotel dua malam',
        );
        await ExpenseService.deleteExpense(expense.id);

        final List<Budget> budgets = await BudgetService.getBudgets();
        expect(budgets.single.limitAmount, 2000000);
        expect((await BudgetService.getBudget(1)).category, 'Transportasi');
        await BudgetService.createBudget(
          const Budget(
            id: 0,
            title: 'Makanan',
            limitAmount: 500000,
            category: 'Konsumsi',
          ),
        );
        final Budget budget = (await BudgetService.getBudgets()).last;
        await BudgetService.updateBudget(
          Budget(
            id: budget.id,
            title: 'Konsumsi harian',
            limitAmount: 600000,
            category: budget.category,
          ),
        );
        expect((await BudgetService.getBudget(budget.id)).limitAmount, 600000);
        await BudgetService.deleteBudget(budget.id);

        expect(
          fake.requests.every(
            (http.Request request) =>
                request.headers['authorization'] == 'Bearer mock-token',
          ),
          isTrue,
        );
        for (final String resource in <String>[
          'packing_lists',
          'expenses',
          'budgets',
        ]) {
          expect(
            fake.requests.any(
              (http.Request request) =>
                  request.method == 'POST' &&
                  request.url.path == '/api/$resource',
            ),
            isTrue,
          );
        }
      }, () => fake.client);
    },
  );

  test(
    'service melempar ApiException dengan pesan error dari server',
    () async {
      final MockClient errorClient = MockClient((http.Request request) async {
        return http.Response(
          jsonEncode(<String, String>{
            'message': 'Nama destinasi sudah dipakai.',
          }),
          422,
          headers: const <String, String>{'content-type': 'application/json'},
        );
      });

      await http.runWithClient(() async {
        await expectLater(
          DestinationService.createDestination(
            const Destination(
              id: 0,
              name: 'Pantai Kuta',
              location: 'Badung, Bali',
              ticketPrice: 50000,
              categoryId: 1,
              cityId: 1,
            ),
          ),
          throwsA(
            isA<ApiException>()
                .having(
                  (ApiException error) => error.message,
                  'message',
                  'Nama destinasi sudah dipakai.',
                )
                .having(
                  (ApiException error) => error.statusCode,
                  'statusCode',
                  422,
                ),
          ),
        );
      }, () => errorClient);
    },
  );

  test('mode demo: login akun contoh dan CRUD katalog tanpa HTTP', () async {
    AppConstants.useDemoMode = true;
    DemoStore.reset();
    SharedPreferences.setMockInitialValues(<String, Object>{});

    final AuthResult wrong = await AuthService.login(
      identifier: 'demo@trive.id',
      password: 'salah123',
    );
    expect(wrong.success, isFalse);

    final AuthResult ok = await AuthService.login(
      identifier: 'demo@trive.id',
      password: 'password123',
    );
    expect(ok.success, isTrue);
    expect(await AuthService.isLoggedIn(), isTrue);

    final List<Destination> before = await DestinationService.getDestinations();
    expect(before, isNotEmpty);

    await DestinationService.createDestination(
      const Destination(
        id: 0,
        name: 'Raja Ampat',
        location: 'Papua Barat',
        ticketPrice: 100000,
        description: 'Kepulauan indah.',
        categoryId: 1,
        cityId: 1,
      ),
    );
    final List<Destination> after = await DestinationService.getDestinations();
    expect(after, hasLength(before.length + 1));
    final Destination created = after.last;
    expect(created.name, 'Raja Ampat');

    await DestinationService.updateDestination(
      Destination(
        id: created.id,
        name: 'Raja Ampat Barat',
        location: 'Papua Barat',
        ticketPrice: 100000,
        description: 'Kepulauan indah.',
        categoryId: 1,
        cityId: 1,
      ),
    );
    final Destination updated = await DestinationService.getDestination(
      created.id,
    );
    expect(updated.name, 'Raja Ampat Barat');

    await DestinationService.deleteDestination(created.id);
    expect(
      (await DestinationService.getDestinations()).any(
        (Destination item) => item.id == created.id,
      ),
      isFalse,
    );

    await ExpenseService.createExpense(
      const Expense(
        id: 0,
        title: 'Kopi',
        category: 'Konsumsi',
        amount: 25000,
        date: '2026-12-23',
      ),
    );
    final Expense demoExpense = (await ExpenseService.getExpenses()).last;
    expect(demoExpense.title, 'Kopi');
    await ExpenseService.updateExpense(
      Expense(
        id: demoExpense.id,
        title: 'Sarapan',
        category: demoExpense.category,
        amount: demoExpense.amount,
        date: demoExpense.date,
      ),
    );
    expect((await ExpenseService.getExpense(demoExpense.id)).title, 'Sarapan');
    await ExpenseService.deleteExpense(demoExpense.id);

    await PackingListService.createPackingList(
      const PackingItem(
        id: 0,
        itemName: 'Kamera',
        quantity: 1,
        isPacked: false,
      ),
    );
    final PackingItem demoPackingItem =
        (await PackingListService.getPackingLists()).last;
    expect(
      (await PackingListService.getPackingList(demoPackingItem.id)).itemName,
      'Kamera',
    );
    await PackingListService.deletePackingList(demoPackingItem.id);

    await BudgetService.createBudget(
      const Budget(
        id: 0,
        title: 'Belanja',
        limitAmount: 300000,
        category: 'Oleh-oleh',
      ),
    );
    final Budget demoBudget = (await BudgetService.getBudgets()).last;
    expect((await BudgetService.getBudget(demoBudget.id)).limitAmount, 300000);
    await BudgetService.deleteBudget(demoBudget.id);
  });
}
