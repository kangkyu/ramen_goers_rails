# Ramen Goers

A Rails app for finding ramen restaurants, checking in to them, and ranking them by visits. See `README.md` for setup, environment variables and deployment.

## Tech Stack

- Ruby 3.4, Rails 8.1, PostgreSQL
- Server-rendered ERB with Hotwire (Turbo and Stimulus)
- JavaScript through importmap, Tailwind CSS 4 through `tailwindcss-rails`, assets through Propshaft
- Active Storage for photos: local disk in development, Google Cloud Storage in production when `GCS_BUCKET` is set
- Minitest with fixtures

There is no Node toolchain: no `package.json`, bundler or React. Don't add one. Add JavaScript libraries with `bin/importmap pin <name>`.

## Commands

```bash
bin/dev                         # Rails server and Tailwind watcher, port 3000
bin/rails test                  # Tests
bin/rails test test/models/restaurant_test.rb   # One file
bin/rubocop                     # Ruby style
bin/brakeman --no-pager         # Security scan
bin/rails tailwindcss:build     # Build the CSS once
bin/ci                          # Setup, style, security scans and all tests
```

## Where Things Are

- `app/controllers/pages_controller.rb`: landing page
- `app/controllers/sessions_controller.rb`: sign-up, login, Google sign-in and logout
- `app/models/photo_upload.rb`: checks and re-encodes uploaded photos
- `app/helpers/application_helper.rb`: `restaurant_photo` and `external_link`
- `app/javascript/controllers/`: Stimulus controllers
- `app/assets/tailwind/application.css`: theme colors and shared classes
- `app/assets/builds/`: generated CSS, ignored by git; don't edit

## Conventions

### Views

- Style with Tailwind utilities in the ERB. Reuse the shared classes `btn-primary`, `btn-outline`, `field` and `ramen-card`.
- Theme colors are defined in the `@theme` block of `app/assets/tailwind/application.css`. There is no `tailwind.config` file.
- Write class names out in full; Tailwind can't find names assembled from pieces.
- Move repeated or long markup into partials.
- Prefer plain links and forms with Turbo. Use a small Stimulus controller only when the page needs one.
- Re-render an invalid form with `status: :unprocessable_entity`, which Turbo requires.

### Data

- Change the schema with migrations; don't edit `db/schema.rb` by hand.
- Show restaurant photos with `restaurant_photo`, which falls back to a placeholder when a photo is missing or its link is broken.
- Preload photos when listing restaurants, with `with_attached_photo`.
- Use `Restaurant.by_visits` for rankings. It loads the visit counts in the same query and leaves out restaurants with no visits.

### Safety

- Guard actions that need an account with `before_action :require_login`. Look up a user's own records through `current_user`, such as `current_user.visits.find(...)`.
- Save uploaded photos through `Restaurant#photo_upload=`, never by attaching the original file. `PhotoUpload` re-encodes them, which strips location data.
- Render links that users submit with `external_link`, which only allows `http` and `https`.
- Don't link a Google sign-in to an existing password account by email. Sign-up doesn't verify emails, so that could hand over someone's account.

## Tests

Add or update tests when behavior changes. Request tests are in `test/integration/`, and model tests are in `test/models/`. Photo tests need the `libvips` system library.
