/// Which shell a vendor is using. Non-vendors are always [shopper].
/// In memory only; resets to [seller] on each sign-in (research R4).
enum AppMode { seller, shopper }
