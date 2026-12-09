# Salim Wazaran Shared Portal Login

## What will change
- Present Salim Wazaran as one portal login, using the existing passkey from the original entry.
- After a successful login, show two choices that open the two existing tank apps.
- Keep other client entries and app links working as they do now.

## Technical details
- The current portal fetches full client rows and checks passkeys in the browser; the public client-read policy exposes those values. Add server-side verification and return only safe directory/app details to the browser, including for the existing client login flow.
- Restrict direct public access to client passkeys, while preserving the current password-reset experience through the server-side flow.
- No profile table or personal profile fields will be added.
- The portal login will choose which app to open; it will not merge the two separate Vercel apps’ own sign-in sessions.