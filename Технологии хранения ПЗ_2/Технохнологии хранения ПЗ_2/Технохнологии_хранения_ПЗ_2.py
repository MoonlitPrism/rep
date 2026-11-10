from pathlib import Path
import json
import pandas as pd

# ЗАГРУЗКА ДАННЫХ
ROOT = Path(r'C:\Users\darks\Downloads\Учебный_комплект_ПР2')

# Загружаем всё как строки (dtype=str), чтобы аккуратно проверять форматы
orders = pd.read_csv(ROOT / 'incoming_orders_2026-03-07.csv', sep=';', encoding='utf-8-sig', dtype=str)
delivery = pd.read_csv(ROOT / 'incoming_delivery_2026-03-07.csv', dtype=str)
payments = pd.read_csv(ROOT / 'payments_2026-03-07.csv', sep=';', encoding='utf-8-sig', dtype=str)

with open(ROOT / 'incoming_web_events_2026-03-07.json', encoding='utf-8') as f:
    raw = json.load(f)
web_events = pd.json_normalize(raw)

# Список для сбора всех проблем
issues = []

def add_issue(source, record_id, rule_id, field, value, message, severity='error', batch_id=None):
    issues.append({
        'batch_id': batch_id,
        'source': source,
        'record_id': record_id,
        'rule_id': rule_id,
        'severity': severity,
        'field': field,
        'source_value': value,
        'message': message,
    })


# РЕАЛИЗАЦИЯ ПРАВИЛ


# ---- ПРАВИЛА ДЛЯ ORDERS ----
# 1. Обязательность order_id
mask = orders['order_id'].isna() | orders['order_id'].eq('')
for _, row in orders[mask].iterrows():
    add_issue('orders', 'UNKNOWN', 'ORD-REQ-01', 'order_id', '', 'Пустой order_id', batch_id=row.get('batch_id'))

# 2. Дубликаты order_id (оставляем только первый, остальные в карантин)
dup_orders = orders[orders['order_id'].duplicated(keep='first') & orders['order_id'].notna()]
for _, row in dup_orders.iterrows():
    add_issue('orders', row['order_id'], 'ORD-DUP-02', 'order_id', row['order_id'], 'Дубликат order_id', batch_id=row.get('batch_id'))

# 3. Проверка статуса (только разрешенные)
allowed_order_statuses = {'processing', 'shipped', 'delivered', 'cancelled', 'refunded'}
bad_status_mask = ~orders['status'].isin(allowed_order_statuses) & orders['status'].notna()
for _, row in orders[bad_status_mask].iterrows():
    add_issue('orders', row['order_id'], 'ORD-VAL-03', 'status', row['status'], 'Неверный статус заказа', batch_id=row.get('batch_id'))

# 4. Проверка суммы (не может быть отрицательной, число)
amount_num = pd.to_numeric(orders['amount'].str.replace(',', '.', regex=False), errors='coerce')
bad_amount_mask = amount_num.notna() & (amount_num < 0)
for idx, row in orders[bad_amount_mask].iterrows():
    add_issue('orders', row['order_id'], 'ORD-VAL-04', 'amount', row['amount'], 'Отрицательная сумма заказа', batch_id=row.get('batch_id'))

# 5. Проверка наличия часового пояса в дате (Warning, оставляем в accepted, но пишем в лог)
# Простая проверка: наличие '+' или 'Z' в конце
bad_time_mask = ~orders['created_at'].str.contains(r'[+Z]', na=False)
for idx, row in orders[bad_time_mask].iterrows():
    add_issue('orders', row['order_id'], 'ORD-TIM-05', 'created_at', row['created_at'], 'Нет часового пояса', severity='warning', batch_id=row.get('batch_id'))


# ---- ПРАВИЛА ДЛЯ DELIVERY ----
# 6. Обязательность order_id
mask = delivery['order_id'].isna() | delivery['order_id'].eq('')
for _, row in delivery[mask].iterrows():
    add_issue('delivery', row['event_id'], 'DEL-REQ-06', 'order_id', '', 'Пустой order_id в доставке', batch_id=row.get('batch_id'))

# 7. Проверка координат (Широта от -90 до 90)
lat_num = pd.to_numeric(delivery['latitude'], errors='coerce')
bad_lat_mask = lat_num.notna() & ((lat_num < -90) | (lat_num > 90))
for idx, row in delivery[bad_lat_mask].iterrows():
    add_issue('delivery', row['event_id'], 'DEL-GEO-07', 'latitude', row['latitude'], 'Широта вне диапазона', batch_id=row.get('batch_id'))

# 8. Проверка статуса доставки (справочник)
allowed_del_statuses = {'assigned', 'picked_up', 'out_for_delivery', 'delivered', 'returned'}
bad_del_status = ~delivery['status'].isin(allowed_del_statuses) & delivery['status'].notna()
for idx, row in delivery[bad_del_status].iterrows():
    add_issue('delivery', row['event_id'], 'DEL-EXC-08', 'status', row['status'], 'Статус вне справочника', batch_id=row.get('batch_id'))


# ---- ПРАВИЛА ДЛЯ WEB_EVENTS ----
# 9. Дубликаты event_id
dup_events = web_events[web_events['event_id'].duplicated(keep='first') & web_events['event_id'].notna()]
for _, row in dup_events.iterrows():
    add_issue('web_events', row['event_id'], 'WEB-DUP-09', 'event_id', row['event_id'], 'Дубликат event_id', batch_id=row.get('batch_id'))

# 10. Проверка времени (базовая проверка парсинга)
# Ожидаем ISO 8601. Если pandas не может распарсить - значит ошибка.
parsed_web_time = pd.to_datetime(web_events['timestamp'], errors='coerce', utc=True)
bad_web_time = parsed_web_time.isna() & web_events['timestamp'].notna()
for idx, row in web_events[bad_web_time].iterrows():
    add_issue('web_events', row['event_id'], 'WEB-TIM-10', 'timestamp', row['timestamp'], 'Невалидная дата', batch_id=row.get('batch_id'))


# ---- ПРАВИЛА ДЛЯ PAYMENTS ----
# 11. Проверка суммы (должна быть > 0)
pay_amount_num = pd.to_numeric(payments['amount'], errors='coerce')
bad_pay_amount = pay_amount_num.notna() & (pay_amount_num <= 0)
for idx, row in payments[bad_pay_amount].iterrows():
    add_issue('payments', row['payment_id'], 'PAY-VAL-11', 'amount', row['amount'], 'Сумма <= 0', batch_id=row.get('batch_id'))

# 12. Проверка валюты (только RUB)
bad_currency = payments['currency'] != 'RUB'
for idx, row in payments[bad_currency].iterrows():
    add_issue('payments', row['payment_id'], 'PAY-CUR-12', 'currency', row['currency'], 'Неверная валюта', batch_id=row.get('batch_id'))

# 13. Поиск дубликатов платежей (по payment_id)
dup_payments = payments[payments['payment_id'].duplicated(keep='first') & payments['payment_id'].notna()]
for idx, row in dup_payments.iterrows():
    add_issue('payments', row['payment_id'], 'PAY-DUP-13', 'payment_id', row['payment_id'], 'Дубликат платежа', batch_id=row.get('batch_id'))

# 14. Проверка формата даты (наличие offset)
bad_pay_time = ~payments['event_time'].str.contains(r'[+Z]', na=False)
for idx, row in payments[bad_pay_time].iterrows():
    add_issue('payments', row['payment_id'], 'PAY-TIM-14', 'event_time', row['event_time'], 'Нет часового пояса', severity='warning', batch_id=row.get('batch_id'))

# ---- МЕЖИСТОЧНИКОВЫЕ ПРАВИЛА ----
# 15. Проверка, что order_id из доставки существует в orders
known_orders = set(orders['order_id'].dropna())
# Заменяем NaN на пустую строку для удобства
del_ord_ids = delivery['order_id'].fillna('')
# Ищем те, которых нет в базе, и которые не пустые (пустые уже отловлены выше)
unknown_orders_mask = ~del_ord_ids.isin(known_orders) & del_ord_ids.ne('')
for idx, row in delivery[unknown_orders_mask].iterrows():
    add_issue('delivery', row['event_id'], 'INT-REF-12', 'order_id', row['order_id'], 'Ссылка на несуществующий заказ', batch_id=row.get('batch_id'))

# РАЗДЕЛЕНИЕ НА ACCEPTED И QUARANTINE

issues_df = pd.DataFrame(issues)

# Находим все ID, у которых есть хотя бы одна ошибка (severity='error')
error_records = issues_df[issues_df['severity'] == 'error']
bad_order_ids = set(error_records[error_records['source'] == 'orders']['record_id'].dropna())
bad_delivery_ids = set(error_records[error_records['source'] == 'delivery']['record_id'].dropna())
bad_web_ids = set(error_records[error_records['source'] == 'web_events']['record_id'].dropna())
bad_pay_ids = set(error_records[error_records['source'] == 'payments']['record_id'].dropna())

# Разделяем ORDERS (обратите внимание: дубликаты мы оставляем в карантине, 
# поэтому проверяем вхождение ИЛИ дубликат по счету)
orders_quarantine = orders[orders['order_id'].isin(bad_order_ids) | orders['order_id'].duplicated(keep='first')]
orders_accepted = orders[~orders.index.isin(orders_quarantine.index)]

# Разделяем DELIVERY
delivery_quarantine = delivery[delivery['event_id'].isin(bad_delivery_ids)]
delivery_accepted = delivery[~delivery['event_id'].isin(bad_delivery_ids)]

# Разделяем WEB_EVENTS
web_quarantine = web_events[web_events['event_id'].isin(bad_web_ids) | web_events['event_id'].duplicated(keep='first')]
web_accepted = web_events[~web_events.index.isin(web_quarantine.index)]

# Разделяем PAYMENTS
payments_quarantine = payments[payments['payment_id'].isin(bad_pay_ids)]
payments_accepted = payments[~payments['payment_id'].isin(bad_pay_ids)]

# Сохраняем результаты в файлы (как требуется в задании)
orders_accepted.to_csv('orders_accepted.csv', index=False, encoding='utf-8-sig')
orders_quarantine.to_csv('orders_quarantine.csv', index=False, encoding='utf-8-sig')
delivery_accepted.to_csv('delivery_accepted.csv', index=False, encoding='utf-8-sig')
delivery_quarantine.to_csv('delivery_quarantine.csv', index=False, encoding='utf-8-sig')
web_accepted.to_csv('web_accepted.csv', index=False, encoding='utf-8-sig')
web_quarantine.to_csv('web_quarantine.csv', index=False, encoding='utf-8-sig')
payments_accepted.to_csv('payments_accepted.csv', index=False, encoding='utf-8-sig')
payments_quarantine.to_csv('payments_quarantine.csv', index=False, encoding='utf-8-sig')

# Сохраняем журнал качества
issues_df.to_csv('quality_log.csv', index=False, encoding='utf-8-sig')

# ФОРМИРОВАНИЕ СВОДКИ (SUMMARY)

summary_data = [
    {'source': 'orders', 'total_records': len(orders), 'accepted_records': len(orders_accepted), 'quarantine_records': len(orders_quarantine)},
    {'source': 'delivery', 'total_records': len(delivery), 'accepted_records': len(delivery_accepted), 'quarantine_records': len(delivery_quarantine)},
    {'source': 'web_events', 'total_records': len(web_events), 'accepted_records': len(web_accepted), 'quarantine_records': len(web_quarantine)},
    {'source': 'payments', 'total_records': len(payments), 'accepted_records': len(payments_accepted), 'quarantine_records': len(payments_quarantine)}
]
summary = pd.DataFrame(summary_data)
summary.to_csv('validation_summary.csv', index=False, encoding='utf-8-sig')

print("=== СВОДКА ВАЛИДАЦИИ ===")
print(summary.to_string(index=False))
print("\nЖурнал ошибок сохранен в quality_log.csv")