# Privacy Policy — Deye Monitor

Deye Monitor does not collect, store on any server, or share any personal data.

- The app connects only to the solar inverter data logger whose IP address you
  enter, on your own local network.
- The inverter IP address, logger serial number and your display preferences
  are stored only on your device.
- There is no analytics, advertising or tracking, and no server of ours.

## Optional: Deye Cloud (away from home)

Only if you turn it on in Settings → Deye Cloud:

- The app signs in to Deye Cloud (developer.deyecloud.com, operated by Deye)
  with the App ID / App Secret and the Deye Cloud account you enter, and reads
  your plant's latest values from there. Requests go directly from your device
  to Deye; nothing passes through any other server.
- Your password is not stored. The app keeps the App Secret, the SHA‑256 hash
  of the password (which is what Deye's API takes) and the session token in the
  Keychain on your device. "Disconnect Deye Cloud" deletes them.
- Deye's own privacy policy applies to the data Deye Cloud holds.

## Solar Glance Pro (subscription)

Purchases and subscriptions are handled entirely by Apple through the App Store.
The app only asks the App Store on your device whether a subscription is active;
it receives no payment details, and nothing about your purchase is sent to us.

Questions: open an issue at https://github.com/mrigne/deye-monitor/issues
