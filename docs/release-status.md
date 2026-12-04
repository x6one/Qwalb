# Automatic photo alignment — 0.6.0

Photos are prepared locally by Apple Vision using eye and mouth landmarks, corrected for EXIF and quarter turns, and rendered to each template opening. The largest detected face is selected. Missing or uncertain faces retain automatic central/box fitting with a visible warning. Manual adjustment is optional. Original photo bytes stay in private app storage alongside the prepared copy. Replacing an image resets previous placement. Failed batch imports keep name/photo positions.

Native CI uses a generated portrait to check every character opening, tilt, physical rotation, EXIF, exposure, largest-face choice, and no-face fallback. Published color/line previews use the actual native prepared image. Flutter tests cover storage, replacement, batch ordering, accessibility and compact layouts. Real-device photo-library behavior, physical printing and gBox signing still require Ahmed’s test. No universal success guarantee is claimed.

# 0.5.1 development checkpoint
Scope: twelve generated girl illustrations (Qatari dress, graduation, Eid × four hair/scarf variants), a school passport and a formal frame. The previous catalog and preview assets were removed.

Paired color and line overlays share transparent face masks and normalized bounds. Rebuild with tool/prepare_characters.py (Pillow, NumPy, SciPy) and tool/build_catalog.py. Original generated source images and licenses/manifest.json are included.

The shared composer feeds both screen and PDF. Photo import uses Apple Vision for largest-face selection and EXIF normalization. Missing faces use a central crop with a warning. Manual pinch/position controls are available. Outline mode converts the face to softened thresholded edges.

Not yet verified on a real iPhone: Vision crop and EXIF behavior, diverse-photo compositing and exposure, handheld gesture usability, large-batch performance, airplane-mode first launch, physical printing/duplex, and gBox signing. This checkpoint is not App Store ready.
