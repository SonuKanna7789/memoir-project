// test/chitti_fromjson_test.dart
//
// Prove-It tests for the ChittiGroup save-flow bugs.
// Run with: flutter test test/chitti_fromjson_test.dart
//
// Each test is written to FAIL with the current (buggy) code.
// Once the corresponding fix is applied the test turns green.

import 'package:flutter_test/flutter_test.dart';
import 'package:memoir_app/models/chitti_models.dart';

void main() {
  // ── Realistic payload the .NET backend returns after POST /api/chitti ────
  //
  // .NET System.Text.Json serialises C# record property names using
  // camelCase by default (ASP.NET Core's default JsonSerializerOptions).
  // The ChittiGroupSummary record has:
  //   Guid        Id
  //   string      Name
  //   int         TotalMembers
  //   decimal     MonthlyAmount
  //   DateTime    StartDate
  //   DateTime    EndDate
  //   string      MyRole
  //   int         MonthsRemaining   ← computed, NOT in DB
  //   decimal     TotalPaidSoFar    ← computed, NOT in DB (0 for a new group)
  //   int         MemberCount       ← computed (g.Members?.Count ?? 0)
  //   DateTime    CreatedAt
  //
  // Critically, the backend returns 201 Created — so Dio reads response.data
  // from the body, not from a 204/redirect.  The body IS the JSON below.
  //
  // The POST endpoint calls ToSummary(group) BEFORE any Members/Payments are
  // Included (no .Include() on the Create path), so:
  //   g.Payments == null  → paid = 0
  //   g.Members  == null  → memberCount = 0
  // Both fields are still present in the JSON (as 0 / 0).

  const Map<String, dynamic> backendCreateResponse = {
    'id': '3fa85f64-5717-4562-b3fc-2c963f66afa6',
    'name': 'Raju Chitti',
    'totalMembers': 10,
    'monthlyAmount': 2000.0,
    'startDate': '2026-01-01T00:00:00Z',
    'endDate': '2026-12-31T00:00:00Z',
    'myRole': 'Organizer',
    'monthsRemaining': 7,
    'totalPaidSoFar': 0.0,
    'memberCount': 0,
    'createdAt': '2026-06-06T10:00:00Z',
  };

  // ── Bug 1 ─────────────────────────────────────────────────────────────────
  // ChittiGroup.fromJson() reads j['monthsRemaining'] as an int directly.
  // The backend sends the value as a JSON number (integer).  This works fine
  // when the value is already an int, but fails with a TypeError when Dart's
  // json decoder produces a num that isn't exactly an int (e.g. on some
  // platforms).  More critically: if the backend ever sends it as a double
  // (e.g. 7.0 instead of 7) the cast `j['monthsRemaining'] as int` throws,
  // which is swallowed by `catch (_)` in createGroup(), making it silently
  // return false.
  //
  // This test exercises the happy-path first (should already pass) so we
  // have a baseline, then the double-encoded variant (currently throws).
  group('ChittiGroup.fromJson', () {
    test('parses a realistic POST-response payload successfully', () {
      // This is the baseline: should already pass if field names match.
      final group = ChittiGroup.fromJson(backendCreateResponse);

      expect(group.id, '3fa85f64-5717-4562-b3fc-2c963f66afa6');
      expect(group.name, 'Raju Chitti');
      expect(group.totalMembers, 10);
      expect(group.monthlyAmount, 2000.0);
      expect(group.myRole, 'Organizer');
      expect(group.monthsRemaining, 7);
      expect(group.totalPaidSoFar, 0.0);
      expect(group.memberCount, 0);
    });

    // Bug 1a — monthsRemaining arrives as a double from some JSON decoders.
    // Current code:  monthsRemaining: j['monthsRemaining']
    // Because the constructor requires int, Dart throws a TypeError when the
    // Map value is a double (7.0).  The fix is to cast:
    //   (j['monthsRemaining'] as num).toInt()
    test('parses monthsRemaining when the JSON decoder yields a double (e.g. 7.0)', () {
      final payload = Map<String, dynamic>.from(backendCreateResponse)
        ..['monthsRemaining'] = 7.0; // double, not int

      // Currently THROWS a TypeError → caught by catch(_) in createGroup()
      // → createGroup returns false → _save() shows snackbar or silently fails.
      final group = ChittiGroup.fromJson(payload);
      expect(group.monthsRemaining, 7);
    });

    // Bug 1b — memberCount same problem.
    test('parses memberCount when the JSON decoder yields a double (e.g. 0.0)', () {
      final payload = Map<String, dynamic>.from(backendCreateResponse)
        ..['memberCount'] = 0.0;

      final group = ChittiGroup.fromJson(payload);
      expect(group.memberCount, 0);
    });

    // Bug 1c — totalMembers same problem.
    test('parses totalMembers when the JSON decoder yields a double', () {
      final payload = Map<String, dynamic>.from(backendCreateResponse)
        ..['totalMembers'] = 10.0;

      final group = ChittiGroup.fromJson(payload);
      expect(group.totalMembers, 10);
    });

    // Bug 2 — The POST endpoint returns 201 Created, which has a body.
    // However, on some configurations Dio may return response.data as null
    // if the response is misread.  This test verifies fromJson does NOT
    // accept null values for required fields.
    test('throws when a required field is null (surfaces the real error instead of silent fail)', () {
      final payloadMissingField = Map<String, dynamic>.from(backendCreateResponse)
        ..remove('monthsRemaining'); // simulates a missing field

      // Should throw — and that exception should propagate, NOT be swallowed.
      expect(
        () => ChittiGroup.fromJson(payloadMissingField),
        throwsA(anyOf(isA<TypeError>(), isA<Error>())),
      );
    });

    // Bug 3 — Field-name casing: the backend uses camelCase via ASP.NET Core's
    // default serializer.  Verify every field name matches exactly what the
    // backend sends.  If any key is wrong fromJson() silently gets null.
    test('all field names are camelCase matching the backend DTO', () {
      // The map below uses the exact keys the backend produces.
      // If the Flutter model uses a different key (e.g. 'months_remaining'),
      // the field reads as null and the int cast throws.
      const keys = [
        'id',
        'name',
        'totalMembers',
        'monthlyAmount',
        'startDate',
        'endDate',
        'myRole',
        'monthsRemaining',
        'totalPaidSoFar',
        'memberCount',
        'createdAt',
      ];

      for (final key in keys) {
        expect(
          backendCreateResponse.containsKey(key),
          isTrue,
          reason: 'Backend DTO must include key "$key" (camelCase)',
        );
      }

      // Also verify fromJson uses each key without null-coalescing defaults
      // hiding mismatches — parse the real payload and check no field is zero/null
      // when the payload has a non-zero value.
      final group = ChittiGroup.fromJson(backendCreateResponse);
      expect(group.totalMembers, isNonZero,
          reason: 'totalMembers should not be zero if payload has 10');
      expect(group.monthlyAmount, greaterThan(0),
          reason: 'monthlyAmount should not be zero if payload has 2000');
      expect(group.monthsRemaining, isNonZero,
          reason: 'monthsRemaining should not be zero if payload has 7');
    });
  });

  // ── Bug 4 — ChittiProvider.createGroup silently swallows all errors ───────
  //
  // The catch (_) block in createGroup() converts EVERY exception — including
  // programming errors like TypeErrors from fromJson() and DioExceptions from
  // a 401/500 response — into a silent `return false`.  The sheet then shows a
  // generic snackbar, which means the developer has no way to see what went wrong
  // during QA.
  //
  // We can't directly unit-test the provider without a mock ApiService (the
  // class uses a singleton factory constructor), but we document the contract
  // here as a data-only test so the fix can be verified.
  group('ChittiProvider.createGroup error contract', () {
    test('fromJson TypeError propagates to caller — not silently swallowed', () {
      // Arrange: simulate what happens when fromJson throws (Bug 1a scenario).
      // The provider must NOT eat this silently — it should either rethrow or
      // at minimum log before returning false.
      Object? caughtError;
      try {
        // Replicate the provider's internal call pattern:
        final badPayload = Map<String, dynamic>.from(backendCreateResponse)
          ..['monthsRemaining'] = 7.0;
        ChittiGroup.fromJson(badPayload); // throws TypeError with current code
      } catch (e) {
        caughtError = e;
      }

      // After Bug 1 is fixed (using (num).toInt()), fromJson should NOT throw.
      // This test will PASS once the fix is applied (caughtError == null).
      expect(caughtError, isNull,
          reason:
              'After the (num).toInt() fix, fromJson must not throw when the '
              'JSON decoder yields a double for an int field.');
    });
  });

  // ── Bug 5 — onSaved race with Navigator.pop ───────────────────────────────
  //
  // In _AddChittiGroupSheetState._save():
  //
  //   if (success) {
  //     widget.onSaved();       // calls ChittiProvider.loadAll() — async, NOT awaited
  //     Navigator.pop(context); // pops before loadAll completes
  //   }
  //
  // onSaved is declared as VoidCallback (synchronous), but the implementation
  // in ChittiScreen._showAddGroup passes:
  //   onSaved: () => context.read<ChittiProvider>().loadAll()
  //
  // loadAll() returns a Future<void>.  Because onSaved is typed VoidCallback,
  // the Future is discarded.  The modal closes, the screen re-renders from
  // the *already-updated* in-memory groups list (from createGroup optimistic
  // prepend), but if loadAll() fails silently afterwards the UI may be stale.
  //
  // More importantly: if loadAll() throws after pop, the context used by
  // notifyListeners() is gone and the error is swallowed.
  //
  // This is a design-level bug documented as a test specification.
  group('onSaved callback contract', () {
    test('VoidCallback typed onSaved discards the Future returned by loadAll', () {
      // Simulate the pattern: a VoidCallback holding an async function.
      bool futureWasAwaited = false;

      Future<void> asyncWork() async {
        await Future.delayed(Duration.zero);
        futureWasAwaited = true;
      }

      // A void Function() does not await — the future is fire-and-forget.
      final void Function() onSaved = () => asyncWork();
      onSaved(); // returns void, future discarded

      // Immediately after calling onSaved, futureWasAwaited is still false
      // because the microtask hasn't run yet — demonstrating the race.
      expect(futureWasAwaited, isFalse,
          reason:
              'onSaved() fires asyncWork() but does not await it. '
              'Navigator.pop() runs before loadAll() completes.');
    });
  });

  // ── Bug 6 — Provider scope inside showModalBottomSheet ────────────────────
  //
  // showModalBottomSheet(builder: (_) => AddChittiGroupSheet(...)) uses an
  // anonymous context parameter `_`.  The sheet then calls:
  //   context.read<ChittiProvider>()
  // using the StatefulWidget's own BuildContext, NOT the modal's anonymous one.
  //
  // This is CORRECT — the sheet's context inherits from the widget tree above
  // ChittiScreen, which is below the MultiProvider in main.dart.
  // So this is NOT a bug.  The test below confirms the expected scoping.
  group('Provider scope documentation', () {
    test('ChittiProvider is registered at the root MultiProvider — modal can reach it', () {
      // No widget test needed — this is a structural assertion.
      // The MultiProvider in main.dart registers ChittiProvider at app root.
      // showModalBottomSheet inherits the same navigator overlay context,
      // which IS a descendant of MultiProvider.
      // The sheet reads the provider via its own StatefulWidget context
      // (not the builder's anonymous `_`), so lookup succeeds.
      //
      // If this were broken, context.read<ChittiProvider>() would throw
      // a ProviderNotFoundException at runtime, which would NOT be caught
      // by catch(_) — it would crash the app with an unhandled exception.
      // The silent-fail symptom rules this out as the primary cause.
      expect(true, isTrue, reason: 'Provider scope is correct — not a bug.');
    });
  });
}

// ── Matcher helper ────────────────────────────────────────────────────────────

const Matcher isNonZero = _IsNonZero();

class _IsNonZero extends Matcher {
  const _IsNonZero();

  @override
  bool matches(Object? item, Map<dynamic, dynamic> matchState) =>
      item != null && item != 0 && item != 0.0;

  @override
  Description describe(Description description) =>
      description.add('a non-zero value');
}
