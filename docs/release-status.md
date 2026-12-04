# 0.5.1 development checkpoint
Scope: twelve generated girl illustrations (Qatari dress, graduation, Eid × four hair/scarf variants), a school passport and a formal frame. The previous catalog and preview assets were removed.

Paired color and line overlays share transparent face masks and normalized bounds. Rebuild with tool/prepare_characters.py (Pillow, NumPy, SciPy) and tool/build_catalog.py. Original generated source images and licenses/manifest.json are included.

The shared composer feeds both screen and PDF. Photo import uses Apple Vision for largest-face selection and EXIF normalization. Missing faces use a central crop with a warning. Manual pinch/position controls are available. Outline mode converts the face to softened thresholded edges.

Not yet verified on a real iPhone: Vision crop and EXIF behavior, diverse-photo compositing and exposure, handheld gesture usability, large-batch performance, airplane-mode first launch, physical printing/duplex, and gBox signing. This checkpoint is not App Store ready.
