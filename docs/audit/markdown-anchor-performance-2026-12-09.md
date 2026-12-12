# Markdown anchor validation performance

The documentation validator now parses each Markdown link destination's headings once per run. It still checks each link and uses the same heading normalization and duplicate suffix rules.

On Intel macOS with Python 3.10, the full validator checked 300 links into one synthetic 800-heading document alongside the existing docs. Median wall time fell from 2,754.71 ms to 261.57 ms across six alternating samples after warmup. Both versions produced identical output.
