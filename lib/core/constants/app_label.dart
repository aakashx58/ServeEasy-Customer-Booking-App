/// Centralized UI string constants for ServeEasy iOS.
class AppLabel {
  const AppLabel._();

  // App & Splash
  static const appName = 'ServeEasy';
  static const checkingSession = 'Checking session...';

  // Navigation
  static const navHome = 'Home';
  static const navServices = 'Services';
  static const navNearby = 'Nearby';
  static const navBookings = 'Bookings';
  static const navProfile = 'Profile';

  // Dashboard
  static const featuredOffers = 'Featured';
  static const popularServices = 'Popular Services';
  static const featuredProviders = 'Featured Providers';
  static const seeAll = 'See all';
  static const bookNow = 'Book Now';
  static const exploreNearbyTitle = 'Explore Nearby Providers';
  static const exploreNearbySubtitle =
      'Find top-rated professionals on the live map';
  static const openMap = 'Open Map';
  static const recenterMap = 'Recenter on my location';
  static const notifications = 'Notifications';
  static const noNotificationsYet = 'No booking updates yet.';

  // Auth
  static const welcomeTitle = 'Welcome to ServeEasy';
  static const welcomeSubtitle = 'Sign in to book trusted local services';
  static const email = 'Email';
  static const password = 'Password';
  static const passwordMin8 = 'Password (min 8 characters)';
  static const showPassword = 'Show password';
  static const hidePassword = 'Hide password';
  static const signIn = 'Sign In';
  static const useDemoCredentials = 'Use Demo Credentials';
  static const noAccountRegister = "Don't have an account? Register";
  static const createAccount = 'Create Account';
  static const joinServeEasy = 'Join ServeEasy';
  static const joinSubtitle = 'Book services and track them in real time.';
  static const fullName = 'Full Name';
  static const alreadyHaveAccount = 'Already have an account? Sign In';

  // Services & Nearby
  static const servicesTitle = 'ServeEasy Services';
  static const searchServicesHint = 'Search services...';
  static const clearSearch = 'Clear search';
  static const sortByDistance = 'Sort by distance';
  static const filterByPrice = 'Filter by price';
  static const filterByMaxPrice = 'Filter by Max Price';
  static const sortAndFilter = 'Sort & Filter';
  static const sortBy = 'Sort by';
  static const defaultSort = 'Recommended';
  static const priceLowToHigh = 'Price: Low to High';
  static const priceHighToLow = 'Price: High to Low';
  static const clear = 'Clear';
  static const apply = 'Apply';
  static const unavailable = 'Unavailable';
  static const noServicesFound = 'No services found';
  static const noServicesSubtitle = 'Try clearing your search or price filters.';
  static const resetFilters = 'Reset Filters';
  static const unableToLoadServices = 'Unable to load services.';
  static const selectServiceDetails = 'Select a service to view details';
  static const nearbyProviders = 'Nearby Providers';
  static const view = 'View';
  static const serviceUnavailable = 'Service Currently Unavailable';
  static const offlineBookingDisabled = 'Offline — Booking Disabled';
  static const bookTimeSlot = 'Book Time Slot';

  // Bookings
  static const myBookings = 'My Bookings';
  static const upcoming = 'Upcoming';
  static const completed = 'Completed';
  static const cancelled = 'Cancelled';
  static const noUpcomingBookings = 'No upcoming bookings';
  static const noUpcomingSubtitle = 'Browse services to book your next visit.';
  static const noCompletedBookings = 'No completed bookings';
  static const noCompletedSubtitle = 'Completed bookings will appear here.';
  static const noCancelledBookings = 'No cancelled bookings';
  static const noCancelledSubtitle = 'Cancelled bookings will appear here.';
  static const unableToLoadBookings = 'Unable to load bookings.';
  static const selectBookingTimeline = 'Select a booking to view timeline';
  static const bookingNotFound = 'Booking not found.';
  static const bookService = 'Book Service';
  static const selectDate = 'Select Date';
  static const availableTimeSlots = 'Available Time Slots';
  static const notesLabel = 'Notes for provider (optional)';
  static const notesHint = 'Gate code, parking instructions, etc.';
  static const confirmBooking = 'Confirm Booking';
  static const bookingConfirmedLive =
      'Booking confirmed! Live status updates active.';
  static const statusTimeline = 'Status Timeline';
  static const cancelBooking = 'Cancel Booking';
  static const offlineCannotCancel = 'Offline — Cannot Cancel';
  static const cancelBookingTitle = 'Cancel Booking?';
  static const keepBooking = 'Keep Booking';
  static const yesCancel = 'Yes, Cancel';
  static const cancelledStatus = 'Cancelled';
  static const bookingWasCancelled = 'This booking was cancelled.';
  static const mockWsSimulate = 'Mock WebSocket: Simulate admin status change';

  // Profile
  static const profile = 'Profile';
  static const guest = 'Guest';
  static const verifiedCustomer = 'ServeEasy Member';
  static const totalBookings = 'Total';
  static const securityAndEnv = 'Environment & Security';
  static const preferences = 'App Info';
  static const pushNotifications = 'Push Notifications';
  static const pushNotificationsSubtitle = 'Booking confirmations & live status';
  static const locationAccess = 'Location Access';
  static const locationAccessSubtitle = 'Show nearby providers & distance';
  static const permissionDeniedSettings =
      'Permission denied. Please enable it in device Settings.';
  static const cancel = 'Cancel';
  static const openSettings = 'Open Settings';
  static const enableLocationTitle = 'Enable Location Access';
  static const enableLocationMessage =
      'Location permission is turned off in device settings. Open Settings to allow location access?';
  static const enableNotificationsTitle = 'Enable Push Notifications';
  static const enableNotificationsMessage =
      'Notification permission is turned off in device settings. Open Settings to enable notifications?';
  static const locationPaused = 'Location access paused in app.';
  static const locationEnabled = 'Location access enabled.';
  static const notificationsMuted = 'Booking notifications muted.';
  static const notificationsEnabled = 'Push notifications enabled.';
  static const appearance = 'Appearance';
  static const themeSystem = 'System';
  static const themeLight = 'Light';
  static const themeDark = 'Dark';
  static const appVersion = 'App Version';
  static const apiEnvironment = 'API Environment';
  static const mockApiLabel = 'In-App Mock API + Mock WebSocket';
  static const tokenStorage = 'Token Storage';
  static const keychainSubtitle = 'iOS Keychain / Android Keystore';
  static const logOut = 'Log Out';

  // Common States
  static const offlineBannerMessage =
      'You are offline. Showing cached data; server actions are disabled.';
  static const somethingWentWrong = 'Something went wrong';
  static const retry = 'Retry';
  static const selectItemDetails = 'Select an item to view details';
  static const settings = 'Settings';
  static const appVersionValue = '1.0.0';
  static const backToHome = 'Back to home';

  // Dynamic formatted labels
  static String greeting(String name) => 'Hi, $name';
  static String bookingTitle(String id) => 'Booking #$id';
  static String cancelBookingConfirm(String name, String date) =>
      'Are you sure you want to cancel $name on $date?';
  static String notesPrefix(String notes) => 'Notes: $notes';
  static String lastUpdated(String formatted) => 'Last updated: $formatted';
  static String providersNearbyCount(int count) => '$count providers nearby';
  static String upToPrice(double price) =>
      'Up to \$${price.toStringAsFixed(0)}';
}
