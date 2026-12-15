#!/usr/bin/env python3

import argparse
import pathlib
import shutil
import sys

import tqdm


def bytes_to_human_str(b: int) -> str:
    prefixes = ["", "k", "M", "G", "T"]
    prefix_count = len(prefixes)
    n_prefix = 0
    while (b >= 1024.0) and (n_prefix + 1 < prefix_count):
        b /= 1024.0
        n_prefix += 1

    return f"{b:.2f} {prefixes[n_prefix]}B"


def get_target_path(
    source_path: pathlib.Path,
    target_base_path: pathlib.Path,
) -> pathlib.Path:
    """
    Return the path that `source_path` is copied to, below `target_base_path`.
    """
    source_filename = str(source_path.absolute())
    assert source_filename.startswith("/")
    return target_base_path.joinpath(source_filename[1:])


def get_args():
    parser = argparse.ArgumentParser(description="")
    parser.add_argument("source_paths", metavar="source_path", nargs="+", type=str, help="Path(s) which should be copied recursively.")
    parser.add_argument("-t", "--target-base-path", type=str, default="/dev/shm", help="Target base path.")
    parser.add_argument("-d", "--debug", action="store_true", help="Display full stack trace on error.")
    args = parser.parse_args()
    return args


def main(args):
    source_paths = tuple(pathlib.Path(path) for path in args.source_paths)
    target_base_path = pathlib.Path(args.target_base_path)

    if not target_base_path.exists():
        raise FileNotFoundError(f"Target base path '{target_base_path}' does not exist")

    # check all source paths before scanning, so a typo doesn't silently copy nothing
    for source_path in source_paths:
        if not source_path.exists():
            raise FileNotFoundError(f"Source path '{source_path}' does not exist")

    print(f"Scanning for files to copy...")
    paths_to_copy = []
    with tqdm.tqdm(leave=True, unit=" files") as scan_pbar:
        for source_path in source_paths:
            if source_path.is_file():
                paths_to_copy.append(source_path)
                scan_pbar.update(1)
            else:
                for path in source_path.glob("**/*"):
                    if path.is_file():
                        paths_to_copy.append(path)
                        scan_pbar.update(1)
    size_to_copy = sum(path.stat().st_size for path in paths_to_copy)
    print(f"Found {len(paths_to_copy)} file(s) ({bytes_to_human_str(size_to_copy)}) to copy")

    # check free space before copying (target files that already exist get overwritten,
    # so their space is reused); approximate, as block overhead is not taken into account
    size_existing = 0
    for path in paths_to_copy:
        target_path = get_target_path(
            source_path=path,
            target_base_path=target_base_path,
        )
        if target_path.is_file():
            size_existing += target_path.stat().st_size
    size_needed = size_to_copy - size_existing
    size_free = shutil.disk_usage(path=target_base_path).free
    if size_needed > size_free:
        raise RuntimeError(
            f"Not enough free space in '{target_base_path}': expected at least "
            f"'{bytes_to_human_str(size_needed)}', but only "
            f"'{bytes_to_human_str(size_free)}' are free"
        )

    print("Copying files...")
    size_copied = 0
    with tqdm.tqdm(total=size_to_copy, leave=True, unit="B", unit_scale=True, unit_divisor=1024) as copy_pbar:
        for (n_path, path) in enumerate(paths_to_copy):
            source_path = path.absolute()
            target_path = get_target_path(
                source_path=source_path,
                target_base_path=target_base_path,
            )
            target_path.parent.mkdir(parents=True, exist_ok=True)

            shutil.copy2(source_path, target_path)
            size_copied = source_path.stat().st_size
            copy_pbar.update(size_copied)
            #print(f"[{n_path + 1}/{len(paths_to_copy)}]  [{bytes_to_human_str(size_copied)} / {bytes_to_human_str(size_to_copy)}]  {target_path}")


if __name__ == "__main__":
    args = get_args()
    try:
        main(args=args)
    except Exception as e:
        if args.debug:
            raise e
        else:
            print("ERROR: {} ({})".format(e, type(e).__name__))
            sys.exit(1)
