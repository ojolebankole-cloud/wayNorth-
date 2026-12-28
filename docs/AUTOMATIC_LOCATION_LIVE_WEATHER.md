# WAY/NORTH — Automatic Location & Live Weather

## Implemented
- Device/browser geolocation through `geolocator`; requests location permission and respects denied/denied-forever states.
- Current weather from Open-Meteo Forecast API: temperature, feels-like temperature, relative humidity, wind speed and WMO weather condition code.
- Reverse geocoding through OpenStreetMap Nominatim to display a readable locality; coordinates remain as fallback. Reverse lookup is cached for the current location and only retried after material movement, not on every scheduled weather refresh.
- Automatic refresh on startup and every 30 minutes, plus a manual refresh control.
- Clear loading/error states; weather is not fabricated when permission, location services, or network are unavailable.
- Weather and location stay within the existing desktop welcome strip, retaining the warm glass/coral design. Clickable Open-Meteo and OpenStreetMap attribution links are displayed below the strip.

## Providers, terms and attribution
- Open-Meteo Forecast API: free without API key for non-commercial use; weather data CC BY 4.0. Display attribution is required.
- OpenStreetMap Nominatim: community geocoding service; follow its usage policy and keep requests modest. Reverse lookup is best-effort; coordinates remain available if lookup fails. Results are cached to avoid unnecessary repeat requests.
- Geolocator uses the operating system/browser location permission. The app does not silently bypass permission.

## Platform notes
- Windows desktop requires Windows Location Services enabled and the user to grant location access to desktop apps.
- Desktop web requires HTTPS (or localhost) and the user to allow browser location access.
- Weather refreshes every 30 minutes to avoid excessive public API traffic.
- The free Open-Meteo hosted API is for non-commercial use. A commercial deployment needs an appropriate licence or a self-hosted instance.

## Verification status
Source and dependency integration completed; runtime compilation and permission-flow verification were not run in this environment. No claim is made that a Windows build or browser run has passed.
