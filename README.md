# Стек технологій програмування — Ruby

## Інформація про студента

- **Студент:** Федорченко Дар'я
- **Група:** КС-31
- **Навчальний рік:** 2026–2027
- **Мова програмування:** Ruby

## Про репозиторій

Цей репозиторій містить лабораторні та практичні роботи, виконані в межах дисципліни «Стек технологій програмування».

Кожна лабораторна робота розміщується в окремій директорії.

## Прогрес виконання

| № | Назва роботи | Статус | Посилання |
|---|---|---|---|
| 1 | Основи Ruby: статистика тексту, «Вгадай число», «Камінь, ножиці, папір» | ✅ Виконано | [lab01](./lab01) |
| 2 | Пиріг з родзинками | ✅ Виконано | [lab02](./lab02) |
| 3 | Гра «Судоку» | ✅ Виконано | [lab03](./lab03) |
| 4 | Гра «Морський бій» | ✅ Виконано | [lab04](./lab04) |
| 5 | ExpenseTracker | ✅ Виконано | [lab05](./lab05) |
| 6 | Аналіз успішності студентів (CSV) | ✅ Виконано | [lab06](./lab06) |
| 7 | Обробка замовлень (Block, Proc, Lambda) | ✅ Виконано | [lab07](./lab07) |
| 8 | Валідація даних користувачів | ✅ Виконано | [lab08](./lab08) |
| 9 | EventBus | ✅ Виконано | [lab09](./lab09) |

**Позначення статусів:**

- ⬜ Не розпочато
- 🚧 У процесі виконання
- ✅ Виконано
- 🔄 Потребує доопрацювання

## Структура репозиторію

```text
ruby-course/
├── README.md
├── lab01/   word_stats.rb, guess_number.rb, rock_paper_scissors.rb
├── lab02/   main.rb
├── lab03/   main.rb
├── lab04/   main.rb, lib/battleship/ (поле, корабель, комп'ютер, гра, меню)
├── lab05/   bin/expense_tracker.rb, lib/expense_tracker/, data/
├── lab06/   main.rb, lib/, data/students.csv
├── lab07/   main.rb, orders.rb
├── lab08/   main.rb, validation.rb
└── lab09/   main.rb, event_bus.rb
```

## Як запустити програму

Для виконання лабораторних робіт необхідно встановити Ruby.

**Перевірка версії Ruby:**

```bash
ruby --version
```

**Приклад запуску лабораторної роботи:**

```bash
ruby lab01/word_stats.rb
ruby lab01/guess_number.rb
ruby lab01/rock_paper_scissors.rb
ruby lab02/main.rb
ruby lab03/main.rb
ruby lab04/main.rb
ruby lab05/bin/expense_tracker.rb
ruby lab06/main.rb
ruby lab07/main.rb
ruby lab08/main.rb
ruby lab09/main.rb
```

Для lab05 є приклад файла для імпорту: `lab05/data/import_example.json`.

---

**Останнє оновлення:** 25.12.2026
