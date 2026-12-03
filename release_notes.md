## Hotel Reservation App v0.2.0-prototype

Milestone M2: Design and Prototype (Week 9)

### What works
- Booking form with validation for name, phone, check-in date, and hotel policy
- Date picker, guest slider, room type buttons, and breakfast switch
- Room list screen with one expansion panel for each room type
- Snack bar message after a valid booking
- Seaview Hotel design: brown and cream theme, welcome banner, rounded fields, room summary card
- Animations: Hero hotel icon between screens, AnimatedSwitcher room preview

### Quality
- 22 automated tests: validator unit tests and widget tests (REQ-12, AC1 to AC5)
- Line coverage 96.7% (minimum 60%)
- CI runs analyze and tests on every push and pull request
- CI uploads the coverage report as the coverage-report artifact

### Known gaps
- Bookings are not saved yet
- Only two screens exist in this lab app