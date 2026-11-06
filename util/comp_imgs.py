import argparse
import subprocess
import sys
import numpy as np

from pathlib import Path
from PIL import Image, ImageChops
from dataclasses import dataclass


def info(msg: str) -> None:
	print(msg)


def error(msg: str) -> None:
	print(f"(postsim error): {msg}", file=sys.stdout)


@dataclass
class CompareResult:
	returncode: int
	stderr: str

def compare_ae(ref_file, uut_file, diff_file) -> CompareResult:
	try:
		ref = Image.open(ref_file).convert("RGB")
		uut = Image.open(uut_file).convert("RGB")
	except Exception as e:
		return CompareResult(returncode=2, stderr=str(e))

	if ref.size != uut.size:
		return CompareResult(
			returncode=2,
			stderr=f"image dimensions differ: {ref.size} vs {uut.size}"
		)

	ref_arr = np.asarray(ref)
	uut_arr = np.asarray(uut)

	diff_mask = np.any(ref_arr != uut_arr, axis=2)
	ae = int(diff_mask.sum())

	if ae > 0:
		faded = (ref_arr * 0.2 + 255 * 0.8).astype(np.uint8)

		diff_arr = np.abs(ref_arr.astype(np.int16) - uut_arr.astype(np.int16)).astype(np.uint8)
		highlight = np.array([255, 0, 0], dtype=np.uint8)

		out = faded.copy()
		out[diff_mask] = (diff_arr[diff_mask] * 0.2 + highlight * 0.8).astype(np.uint8)

		Image.fromarray(out, "RGB").save(diff_file)
		return CompareResult(returncode=1, stderr=str(ae))
	else:
		return CompareResult(returncode=0, stderr="")

def main():
	parser = argparse.ArgumentParser(description="Check simulation output against reference.")
	parser.add_argument("--out-dir", type=Path, default=Path("out"), help="Directory with output frames")
	parser.add_argument("--ref-dir", type=Path, default=Path("ref"), help="Directory with reference frames")
	args = parser.parse_args()

	uut_files = list(args.out_dir.glob("*.ppm"))
	ref_files = list(args.ref_dir.glob("*.ppm"))

	if len(uut_files) != len(ref_files):
		error(f"number of output frames differs: uut={len(uut_files)}, ref={len(ref_files)}")
		sys.exit(1)

	info(f"ok: both directories contain {len(uut_files)} frame(s)")

	diff_file = Path("diff.png").absolute()

	for i, (uut_file, ref_file) in enumerate(zip(uut_files, ref_files)):
		result = compare_ae(ref_file, uut_file, diff_file)

		if result.returncode == 2:
			diff_file.unlink(missing_ok=True)
			error(f"compare failed on frame {i}: {result.stderr.strip()}")
			sys.exit(1)

		if result.returncode != 0:
			differing_pixels = result.stderr.strip()
			error(f"frame {i} ({uut_file.name}) differs ({differing_pixels} pixel(s)), diff saved to {diff_file}")
			sys.exit(1)

		diff_file.unlink(missing_ok=True)
		info(f"ok: frame {i} ({uut_file.name}) matches")

	info(f"ok: all {len(uut_files)} frame(s) match")


if __name__ == "__main__":
	main()
