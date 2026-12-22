# Validity Editor

**[Open the browser demo](https://abap-business.github.io/app-ca-validity-editor/)** · No SAP login required.

Apply a temporary override to inclusive date ranges and find gaps. Use YYYYMMDD dates. Enter one existing period per line as start;end;value. The override wins on both boundary dates.

Start with the prefilled example. Change **Override from** to `20260101` and
choose **Apply override**. Look for **Periods: 3 / gaps: 1**. Choose **Example** to reset.

## Installation

Install [abap2UI5](https://github.com/abap2UI5/abap2UI5) and
[abap-ca-validity](https://github.com/abap-business/abap-ca-validity) with abapGit.
Install this repository separately and start `Z2UI5_CL_CA_VALIDITY_EDITOR` in abap2UI5.
The app works with manual inputs only. No SAP records are read or posted.
Use sample data in the demo. Refreshing the page clears the session.

## Checks and browser build

With Node.js 22 and Git, run `npm ci` and `npm test` at the root.
The Pages build transpiles pinned ABAP sources and loads OpenUI5 from its CDN.
It uses the [PDF editor](https://github.com/abap-documents/app-pdf-form-editor)
browser bootstrap and webpack configuration (MIT, see web/LICENSE).

```sh
cd web
npm ci
npm run build
npx playwright install chromium
npm test
npm run serve
```
