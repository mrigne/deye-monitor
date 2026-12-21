# Відео для App Review — 1.3.0 (Solar Glance Pro + Deye Cloud)

Навіщо: рецензент Apple не має інвертора Deye й акаунта Deye Cloud, тож форму
підключення він пройти не зможе. Відео показує, що Pro справді працює з реальним
інвертором через хмару, поза домашньою мережею.

Файл: `appstore/review/solar-glance-1.3-cloud.mp4` (папка `review/` не в git).
Завантажити: App Store Connect → версія 1.3.0 → App Review Information → **Attachment**.

## Підготовка

- Записувати на iPhone з **TestFlight-збіркою 1.3.0**, Sandbox-акаунт без активної підписки
  (якщо вже підписаний: Налаштування → App Store → Sandbox Account → Manage → скасувати,
  або видалити й перевстановити застосунок — підписка в Sandbox усе одно спливає швидко).
- Мова телефону — англійська (рецензент читає англійською). Або залишити українську, якщо
  застосунок до того часу буде перекладено.
- App ID / App Secret із developer.deyecloud.com скопіювати заздалегідь (у нотатки), щоб
  вставити одним рухом. App Secret і пароль у полях приховані; App ID і email видно —
  якщо не хочеш їх світити, після запису розмий їх у Фото → Редагувати не вийде, тож краще
  вставити і швидко прокрутити, або обрізати ці кадри.
- Додати на екрани заздалегідь віджети Solar Glance: середній на «Додому», прямокутний на
  заблокованому екрані.
- Режим «Не турбувати», щоб не вискакували сповіщення.
- Пункт керування → Запис екрана, мікрофон вимкнений.

## Сценарій (≈ 60–90 с)

1. **Поза домом.** Відкрити Пункт керування й показати, що **Wi‑Fi вимкнено**
   (лише мобільний інтернет). Це головний доказ, що дані йдуть із хмари, а не з локальної мережі.
2. Відкрити Solar Glance → ⚙︎ Settings → **Deye Cloud** (показує «Pro»).
3. Екран **Solar Glance Pro**: видно Pro Monthly (1 тиждень безкоштовно, далі ціна) і Pro Yearly,
   посилання Terms / Privacy, Restore. Обрати **Pro Monthly → Subscribe**, підтвердити
   Sandbox-покупку.
4. Після покупки з'являється форма **Deye Cloud**. Вставити App ID, App Secret, логін, пароль
   → **Connect**. Показати зелене «Connected. Latest cloud data is N min old.» і блок
   Connected (Plant, Inverter, Region).
5. Закрити налаштування → головний екран: живі значення (сонце, батарея, навантаження,
   мережа) з позначкою **Deye Cloud** і віком даних. Потягнути вниз для оновлення.
6. Вийти на екран «Додому» → віджет показує ті самі значення. Заблокувати телефон →
   віджет на заблокованому екрані.
7. Повернутися: Settings → видно статус Pro і кнопку **Manage subscription** (натиснути,
   показати системний аркуш, закрити).

Зупинити запис. Обрізати початок/кінець у Фото.

## Рядок для Notes (додати в кінець App Review Notes)

```
A screen recording is attached: on cellular data only (Wi‑Fi off), the app is subscribed to Pro with a Sandbox account, connected to Deye Cloud with a real Deye account and API key, and shows live data from a real inverter in the app and in the Home and Lock Screen widgets. Deye Cloud needs the user's own inverter and Deye account, so it can't be set up without the hardware; all other features can be checked with "Try demo".
```
