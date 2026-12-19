# Реліз 1.3: Deye Cloud і Solar Glance Pro

Тексти, що змінюються в App Store Connect для версії **1.3.0**. Решта (назви,
keywords, категорія, скріншоти) лишається як у [LISTING.md](LISTING.md).

## Порядок дій

1. Злити `feature/deye-cloud` і `feature/pro-subscription` у `main`, поставити тег `v1.3.0` і відправити його.
   Workflow **App Store** завантажить збірки iPhone і Mac (≈15–20 хв), а потім вони пройдуть обробку в App Store Connect (≈10–30 хв).
2. App Store Connect → застосунок → **Distribution** → «+» біля iOS App → **1.3.0**.
3. **Build** → вибрати збірку 1.3.0.
4. **In-App Purchases and Subscriptions** → «+» → позначити **Pro Yearly**, **Pro Monthly** (група додасться сама).
5. Оновити тексти нижче, **Save** → **Add for Review** → **Submit for Review**.
6. Те саме для Mac (**Solar Glance – Menu Bar**), коли там будуть підписки з ID `…mac.pro…`.

---

## What's New in This Version

**English**
```
• Away from home: connect Deye Cloud and see your inverter from anywhere — in the app and in your widgets. Cloud data is a few minutes old; at home the app still reads the inverter live.
• Solar Glance Pro: Deye Cloud access is part of the new Pro subscription. Try it free for a week.
• Reading the inverter on your home network stays free, as before.
```

**Українська**
```
• Поза домом: підключіть Deye Cloud і дивіться на інвертор звідусіль — у застосунку та віджетах. Дані з хмари запізнюються на кілька хвилин; удома застосунок і далі читає інвертор наживо.
• Solar Glance Pro: доступ до Deye Cloud входить у нову підписку Pro. Перший тиждень безкоштовно.
• Читання інвертора в домашній мережі, як і раніше, безкоштовне.
```

## Promotional Text

**English** (≤170)
```
Solar, battery, home load and grid status live on your Home Screen, Lock Screen or menu bar. At home it's free; with Pro, from anywhere via Deye Cloud.
```

**Українська**
```
Сонце, батарея, споживання і мережа наживо на екрані «Додому», заблокованому екрані чи в рядку меню. Удома безкоштовно, з Pro звідусіль через Deye Cloud.
```

## Description — iPhone (English)

```
Solar Glance shows what your hybrid solar inverter is doing right now — solar power, battery charge, home consumption and the grid — and keeps it on your Home Screen and Lock Screen.

At home it talks directly to the inverter's Solarman Wi‑Fi data logger on your network: live data, no account, no sign-in. Away from home, Solar Glance Pro connects to Deye Cloud so you can check the battery and the grid from anywhere.

WORKS WITH
• Deye hybrid inverters (single-phase and three-phase), and other inverters that use the same register map, such as Sunsynk
• Solarman Wi‑Fi data loggers (the stick on the inverter; you need its IP address and serial number)

LIVE OVERVIEW
• Solar power, home load, grid import/export and grid voltage
• Battery charge, power and charging state
• Grid on/off at a glance — know instantly when there's an outage
• Today's solar, consumption, import and export in kWh

WIDGETS
• Home Screen widgets — small and medium, with a tap-to-refresh button
• Lock Screen widgets — battery gauge, a one-line summary, and a rectangular widget with any three values you choose

ANY PARAMETER YOU WANT
• PV strings, battery voltage and current, temperatures, generator port, battery capacity and more
• Even raw inverter registers — pin anything to the main screen or the Lock Screen

SOLAR GLANCE PRO (SUBSCRIPTION)
• Your inverter from anywhere through Deye Cloud, in the app and in the widgets
• Cloud data is updated by the logger every few minutes; the app always shows how old it is
• Monthly or yearly, with a free week for new subscribers

PRIVATE BY DESIGN
• At home the app reads the inverter only over your local network
• Deye Cloud is optional; the app talks to it directly, with no server of ours in between
• No analytics, no tracking

Try it without an inverter: tap "Try demo" on the first screen.

Payment is charged to your Apple Account at confirmation of purchase. The subscription renews automatically unless it is cancelled at least 24 hours before the end of the current period; you can manage or cancel it in your Apple Account settings. Any unused part of a free trial is forfeited when you buy a subscription.

Terms of Use: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Privacy Policy: https://github.com/mrigne/deye-monitor/blob/main/docs/PRIVACY.md

Solar Glance is an independent app. It is not affiliated with, endorsed by or sponsored by Ningbo Deye Inverter Technology Co., Ltd., Sunsynk or Solarman. All trademarks belong to their owners and are used only to describe compatibility.
```

## Description — iPhone (Українська)

```
Solar Glance показує, що зараз робить ваш гібридний сонячний інвертор: генерацію панелей, заряд батареї, споживання будинку та мережу — і тримає це на екрані «Додому» та заблокованому екрані.

Удома застосунок підключається напряму до Wi‑Fi‑логера Solarman у вашій мережі: дані наживо, без акаунта і входу. Поза домом Solar Glance Pro підключається до Deye Cloud, тож заряд батареї і стан мережі видно звідусіль.

ПРАЦЮЄ З
• гібридними інверторами Deye (одно- і трифазними) та сумісними, наприклад Sunsynk
• Wi‑Fi‑логерами Solarman (потрібні IP-адреса і серійний номер логера)

НАЖИВО
• генерація сонця, споживання, імпорт і експорт у мережу, напруга мережі
• заряд батареї, потужність і стан заряджання
• чи є світло — одразу видно, коли відключення
• сьогоднішні кВт·год: сонце, споживання, імпорт, експорт

ВІДЖЕТИ
• на екрані «Додому» — малий і середній, з кнопкою оновлення
• на заблокованому екрані — заряд батареї, рядок зі зведенням і прямокутний віджет із трьома будь-якими значеннями

БУДЬ-ЯКІ ПАРАМЕТРИ
• рядки PV, напруга і струм батареї, температури, порт генератора, ємність батареї тощо
• навіть сирі регістри інвертора

SOLAR GLANCE PRO (ПІДПИСКА)
• інвертор звідусіль через Deye Cloud — у застосунку і віджетах
• логер оновлює хмару раз на кілька хвилин; застосунок завжди показує, наскільки дані давні
• щомісяця або щороку, перший тиждень безкоштовно

ПРИВАТНІСТЬ
• удома застосунок читає інвертор лише через вашу локальну мережу
• Deye Cloud — за бажанням; застосунок звертається до неї напряму, без наших серверів
• без аналітики і стеження

Спробувати без інвертора: на першому екрані натисніть «Try demo».

Оплата списується з вашого облікового запису Apple після підтвердження покупки. Підписка продовжується автоматично, якщо її не скасувати щонайменше за 24 години до кінця поточного періоду; керувати нею можна в налаштуваннях облікового запису Apple. Невикористана частина пробного періоду згорає після купівлі підписки.

Умови використання: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
Політика конфіденційності: https://github.com/mrigne/deye-monitor/blob/main/docs/PRIVACY.md

Solar Glance — незалежний застосунок, не пов'язаний з Ningbo Deye Inverter Technology Co., Ltd., Sunsynk чи Solarman і не схвалений ними. Торгові марки належать їхнім власникам і згадуються лише для опису сумісності.
```

## Description — Mac: що додати

Після абзацу «It connects directly…» вставити:
```
Away from home? Solar Glance Pro adds Deye Cloud, so the menu bar keeps showing your battery and grid status wherever your Mac is. Cloud data is a few minutes old; the age is always shown.
```
Замінити «No cloud, no account, nothing leaves your network.» на:
```
At home: no cloud, no account, nothing leaves your network.
```
І в кінець, перед дисклеймером, той самий абзац про оплату, Terms of Use і Privacy Policy, що й для iPhone.

## App Review Information → Notes (iPhone)

```
Solar Glance reads a hybrid solar inverter (Deye and compatible models) through its Solarman Wi‑Fi data logger on the user's local network (TCP port 8899, Solarman V5 / Modbus). This is free and needs no account.

NEW IN 1.3 — Solar Glance Pro (auto-renewable subscription, group "Solar Glance Pro": Pro Monthly and Pro Yearly, each with a 1-week free trial). Pro unlocks Deye Cloud: viewing the inverter away from home through Deye's official OpenAPI (developer.deyecloud.com), using the user's own Deye account and API key. Requests go directly from the device to Deye; we run no server.

To see the subscription screen: on the first screen tap "Connect via Deye Cloud" (or Settings → Deye Cloud). After subscribing with a Sandbox account, the Deye Cloud setup form appears. Settings shows the Pro status and a "Manage subscription" button. Restore is available on the subscription screen.

To review without the hardware: tap "Try demo (no inverter needed)". Demo mode shows realistic sample data in the app and in all widgets.

Local Network permission is requested only to reach the user's own inverter.

The app is independent and states in its description and in Settings → About that it is not affiliated with or endorsed by Deye, Sunsynk or Solarman; these names are used only to describe compatibility.
```

## App Review Information → Notes (Mac)

Додати до чинних нотаток:
```
NEW IN 1.3 — Solar Glance Pro (auto-renewable subscription: Pro Monthly / Pro Yearly, 1-week free trial) unlocks Deye Cloud for viewing the inverter away from home. To see the subscription screen: open the panel → gear (Settings) → "Away from home: Deye Cloud" → "Get Pro…".
```

## App Privacy

Лишається **Data Not Collected**: покупки обробляє Apple, а запити до Deye Cloud
ідуть з пристрою напряму до Deye, ми їх не отримуємо. Політику конфіденційності
доповнено розділом про підписку (docs/PRIVACY.md).
