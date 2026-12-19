# Solar Glance Pro: підписка

**Pro відкриває:** Deye Cloud, тобто дані поза домом, у застосунку та віджетах.
Локальне читання інвертора лишається безкоштовним.
Збірка `.pkg` (Developer ID, поза App Store) не має StoreKit, тому в ній усе відкрито.

## Код

- `Common/ProAccess.swift`: кеш статусу Pro у спільних налаштуваннях (його читає й віджет), +3 дні запасу на продовження.
- `Pro/ProStore.swift`: StoreKit 2. Перевіряє `currentEntitlements` і слухає `Transaction.updates`.
- `Pro/PaywallView.swift`: `SubscriptionStoreView` від Apple (ціни, пробний період, умови, Restore) і `ProCloudGate`, який показує налаштування хмари або екран підписки.
- `StoreKit/*.storekit`: локальні тести без App Store Connect. Схеми `DeyeMonitoriOS` і `DeyeMonitorMAS` вже під'єднують їх при Run з Xcode.

## App Store Connect (окремо для iPhone і для Mac)

1. **Agreements, Tax, and Banking**: підписаний договір *Paid Apps* і заповнені банк та податки.
   Без цього продукти не завантажаться.
2. **Small Business Program**: подай заявку, щоб комісія Apple була 15%, а не 30%.
3. Застосунок → **Subscriptions** → група **Solar Glance Pro**, у ній два продукти:

| | iPhone | Mac |
|---|---|---|
| Місяць, $2.99 | `ua.com.mrigne.solarglance.pro.monthly` | `ua.com.mrigne.solarglance.mac.pro.monthly` |
| Рік, $19.99 | `ua.com.mrigne.solarglance.pro.yearly` | `ua.com.mrigne.solarglance.mac.pro.yearly` |

   Для кожного: Introductory Offer → **Free, 1 week**, назва й опис (EN + UA) і скріншот екрана підписки для рецензента.
4. Додай підписки до версії застосунку перед відправкою на рецензію.
5. **App Review notes**: «Deye Cloud is a Pro feature; use a Sandbox account to subscribe. Demo mode works without an inverter.»
6. В описі App Store вкажи, що доступ з будь-якого місця входить у Pro, і дай посилання на Terms of Use (стандартна EULA Apple).
