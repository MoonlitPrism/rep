import 'package:flutter_test/flutter_test.dart';
import 'package:agro_planner/main.dart';
void main() { testWidgets('shows AgroPlanner app', (tester) async { await tester.pumpWidget(const AgroApp()); expect(find.text('AgroPlanner'), findsOneWidget); }); }
