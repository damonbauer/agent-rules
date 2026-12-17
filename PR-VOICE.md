# PR voice

Real PR bodies and review comments to match tone against.

## PR bodies

### fix(support-card): remove identifier truncation

**Problem:** Support identifiers were ellipsized on smaller screens, hiding useful values.

**Solution:** Let device ID, channel, bundle ID, and fingerprint wrap instead of truncating. Keep the values selectable.

**Testing:** `yarn tsc` and a focused test command.

### feat(alerts): add transfer details screen

**Problem:** When a billing alert pauses an account, people need the transfer details and receipt instructions to restore it.

**Solution:** Open a Transfer details screen from Resolve on a billing alert and load its details from `GET /api/v2/widgets/{id}`.

**Testing:** `n/a`.

### fix(picker): keep done visible with many locations

**Problem:** With many locations, the location picker sheet puts the Done button offscreen. With one location, the list scrolls when dragged.

**Solution:** Let the sheet content shrink so the location list scrolls while Done stays visible.

**Testing:** `n/a`.

## Review comments

### On a teammate's PR

#### review body with requested changes

> Nice, the call sites are much cleaner.
>
> Two small changes I'd like to see before we merge:
>
> 1. can we make `PillVariant` a string union instead of an enum?
>
> ```ts
> export type PillVariant = 'success' | 'neutral' | 'warning' | 'danger' | 'info';
> ```
>
> That would match other design system components (e.g. `ButtonVariant`). It would also remove the extras imports across a bunch of files.
>
> 2. Could we rename `denied` to `danger`? As far as I can tell, it's used for "Payment not received", "Expired" and "Returned", so it reads as a color, not a status. It also matches the `background.danger.subtle` token.

#### inline comments

> This dropdown has one caller, and it always passes `allSelectedLabel`. Could "empty means all" be the default here? Then the BFF could send the label on the `multi` field, and `CalendarFilters` wouldn't need to check `field.key`.

> If single-region admins stop getting the region field (see backend#123), they still get `scheduledEvents`, but no divider under "Upcoming". Should this check for `scheduledEvents` instead?

#### inline comment

> This adds a team members request to every calendar load. Could we skip it when no event types are selected?

#### approval with a non-blocking cleanup

> Now that `/api/widgets` uses `by-category`, nothing calls `GET /v1/widgets` anymore, so we ought to be able to delete that code:
>
> - `src/feature/factories/WidgetsList.ts`
> - `test/mocks/handlers/feature-api/getWidgetsList.ts`, and its entry in `test/mocks/handlers/feature-api/index.ts`
> - `GetWidgetsList` and `GetWidgetsListResponse` in `src/feature/types.ts`
>
> Since this isn't blocking, it's fine to do now as a follow-up.

#### Short approvals and acknowledgements

> neat, good find

> sgtm 👍🏼

> pre-approving for whenever that last token is reconciled

### Replying to reviewers on my PR

#### closing out a fixed comment

Reviewer: a suggested rewording of a code comment.

> Applied in a1b2c3d4.

#### pushing back on a reviewer's design

Reviewer: the `app-config` access map duplicates `Home`'s `permissions`; what if the tabs went into `Home` instead?

> What if I trim the `app-config` map to just `Reports`, `Inbox`, and `Settings`?
>
> I'd rather not put the tabs in the `Home` response. One major reason: opening the app from a deeplink doesn't load Home at all, so the `Home` query only runs once the `Home` tab renders. Also, the tab bar would then have to wait on all of the `Home` upstream calls (billing, search, calendar, alerts, etc).
>
> If I'm missing something or if you think there's a better way, I'm all ears.

#### accepting a nit with a plan

Reviewer: `src/feature/access.ts` mixes schemas with logic, and `canAccess` has one caller. Not a blocker.

> I'll move things around so it's more like the alerts code:
>
> * `src/feature/access/schema.ts` has the response schemas and the feature and suspension lists
> * `src/feature/access/canAccess.ts` has its method and `ALLOWED_WHEN_SUSPENDED`
>   * Only `toCurrentUser` calls `canAccess`, but I want to keep it here, so the suspension rules stay in one folder
>
> This should keep schemas and logic together but organized slightly better.
