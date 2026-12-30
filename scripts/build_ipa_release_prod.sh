set -e
cd "$(dirname "$0")/.."

# Retire la demande de localisation permanente de geolocator, sinon App Store Connect refuse l'IPA (90683).
export BYPASS_PERMISSION_LOCATION_ALWAYS=1

fvm flutter clean
fvm flutter build ipa --release --flavor prod -t lib/main_prod.dart
open build/ios/ipa