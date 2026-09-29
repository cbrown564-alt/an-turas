#!/usr/bin/env python3
"""Rebuild every county in the atlas boundary file from open data.

Sources
  - Republic of Ireland (26 counties): Tailte Éireann, "Counties - National Statutory
    Boundaries - 2019 - Generalised 20m", CC BY 4.0, via data.gov.ie / ArcGIS Hub.
    Published in Irish Transverse Mercator (EPSG:2157); reprojected to WGS84 here.
  - Northern Ireland (6 counties): OSNI Open Data - Largescale Boundaries - County
    Boundaries (Land & Property Services), published on OpenDataNI under the Open
    Government Licence v3.0.

The two sources are merged into one layer and processed together so that shared edges
are computed once: points are snapped (1 m), gaps and overlaps between the two national
surveys are resolved by `clean` (this is what makes the NI-ROI border and every internal
border coincide), islands under 1 km2 are dropped, and all arcs are simplified once with
Douglas-Peucker at 400 m. Rings stay open and clockwise, with 5 decimal places.

Requires network access and `npx` (mapshaper is fetched at a pinned version).

    python3 tools/build_county_boundaries.py
"""

import json
import subprocess
import tempfile
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ATLAS = ROOT / "ios/AnTuras/Resources/county-boundaries.json"
MAPSHAPER = "mapshaper@0.7.70"

TAILTE_URL = (
    "https://data-osi.opendata.arcgis.com/api/download/v1/items/"
    "7ef9c5102d61424295e98505a00251ea/geojson?layers=0"
)
OSNI_URL = (
    "https://admin.opendatani.gov.uk/dataset/d0385f2d-6beb-4aff-87dc-f1bf357d792d/"
    "resource/108d8567-3ec7-4403-8912-bcc6233bf361/download/"
    "osni_open_data_largescale_boundaries_county_boundaries.geojson"
)

# Source names -> the `en` names used by journey.json.
NORTHERN = {
    "ANTRIM": "Antrim",
    "ARMAGH": "Armagh",
    "DOWN": "Down",
    "FERMANAGH": "Fermanagh",
    "LONDONDERRY": "Derry",
    "TYRONE": "Tyrone",
}
SOUTHERN = [
    "Carlow", "Cavan", "Clare", "Cork", "Donegal", "Dublin", "Galway", "Kerry", "Kildare",
    "Kilkenny", "Laois", "Leitrim", "Limerick", "Longford", "Louth", "Mayo", "Meath",
    "Monaghan", "Offaly", "Roscommon", "Sligo", "Tipperary", "Waterford", "Westmeath",
    "Wexford", "Wicklow",
]

PROCESSING = (
    "Both sources merged; snapped at 1 m; gaps and overlaps between them resolved with "
    "mapshaper clean; islands under 1 km2 removed; Douglas-Peucker 400 m with shared arcs "
    "(mapshaper 0.7.70); 5 decimal places."
)
SOURCE_NOTES = [
    {
        "counties": SOUTHERN,
        "dataset": "Counties - National Statutory Boundaries - 2019 - Generalised 20m",
        "publisher": "Tailte Éireann",
        "licence": "Creative Commons Attribution 4.0 International (CC BY 4.0)",
        "attribution": "Contains data from Tailte Éireann, licensed under CC BY 4.0 "
                       "(https://creativecommons.org/licenses/by/4.0/). Reprojected from ITM to WGS84 "
                       "and simplified; not a survey-accurate boundary.",
        "url": "https://data.gov.ie/dataset/counties-national-statutory-boundaries-2019-generalised-20m",
        "processing": PROCESSING,
    },
    {
        "counties": sorted(NORTHERN.values()),
        "dataset": "OSNI Open Data - Largescale Boundaries - County Boundaries",
        "publisher": "Land & Property Services (OSNI), via OpenDataNI",
        "licence": "Open Government Licence v3.0",
        "attribution": "Contains public sector information licensed under the Open Government Licence v3.0.",
        "url": "https://www.opendatani.gov.uk/@land-property-services/osni-open-data-largescale-boundaries-county-boundaries",
        "processing": PROCESSING,
    },
]


def signed_area(ring):
    return sum(x1 * y2 - x2 * y1 for (x1, y1), (x2, y2) in zip(ring, ring[1:] + ring[:1])) / 2


def download(url, destination):
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(request, timeout=300) as response:
        destination.write_bytes(response.read())


def mapshaper(*arguments):
    subprocess.run(["npx", "-y", MAPSHAPER, *arguments], check=True)


def southern_name(properties):
    return properties["ENGLISH"].title()


def northern_name(properties):
    return NORTHERN[properties["CountyName"]]


def merged_layer(tmp):
    """One feature collection, WGS84, with the atlas `en` name as its only property."""
    tailte_itm, tailte_wgs, osni = (tmp / n for n in ("tailte-itm.geojson", "tailte-wgs84.geojson", "osni.geojson"))
    download(TAILTE_URL, tailte_itm)
    download(OSNI_URL, osni)
    mapshaper("-i", str(tailte_itm), "-proj", "wgs84", "from=EPSG:2157",
              "-o", "precision=0.000001", "format=geojson", str(tailte_wgs))

    features = []
    for path, name_of in ((tailte_wgs, southern_name), (osni, northern_name)):
        for feature in json.loads(path.read_text())["features"]:
            features.append({"type": "Feature",
                             "properties": {"en": name_of(feature["properties"])},
                             "geometry": feature["geometry"]})
    merged = tmp / "merged.geojson"
    merged.write_text(json.dumps({"type": "FeatureCollection", "features": features}))
    return merged


def main():
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        simplified = tmp / "simplified.geojson"
        mapshaper("-i", str(merged_layer(tmp)), "snap", "snap-interval=0.00001",
                  "-clean", "gap-fill-area=2km2",
                  "-filter-islands", "min-area=1km2",
                  "-simplify", "dp", "interval=400",
                  "-o", "precision=0.00001", "format=geojson", str(simplified))
        features = json.loads(simplified.read_text())["features"]

    built = {}
    for feature in features:
        geometry = feature["geometry"]
        polygons = geometry["coordinates"] if geometry["type"] == "MultiPolygon" else [geometry["coordinates"]]
        rings = []
        for polygon in sorted(polygons, key=lambda p: -abs(signed_area(p[0]))):
            ring = [[round(x, 5), round(y, 5)] for x, y in polygon[0]]
            if ring[0] == ring[-1]:
                ring.pop()  # The atlas closes each subpath itself.
            if signed_area(ring) > 0:
                ring.reverse()  # Clockwise exteriors, so every county winds the same way.
            rings.append(ring)
        built[feature["properties"]["en"]] = rings

    expected = set(SOUTHERN) | set(NORTHERN.values())
    if set(built) != expected:
        raise SystemExit(f"Unexpected counties: missing {sorted(expected - set(built))}, "
                         f"extra {sorted(set(built) - expected)}")

    document = {"sources": SOURCE_NOTES,
                "counties": [{"en": name, "rings": built[name]} for name in sorted(built)]}
    ATLAS.write_text(json.dumps(document, ensure_ascii=False, separators=(",", ":")))

    for name in sorted(built):
        print(f"{name:10s} rings={len(built[name]):3d} main={len(built[name][0])}")


if __name__ == "__main__":
    main()
