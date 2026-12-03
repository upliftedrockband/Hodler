/// Native builds have no public landing route, so they always start at setup.
bool shouldOpenAppFromUrl() => false;

void markAppEntryInUrl() {}

void markLandingEntryInUrl() {}
