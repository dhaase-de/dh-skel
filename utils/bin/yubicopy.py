#!/usr/bin/env python3

import argparse
import configparser
import pathlib
import shlex
import subprocess
import sys


CONFIG_FILENAME = "yubicopy.conf"


def get_args():
    parser = argparse.ArgumentParser(description="")
    parser.add_argument("-e", "--entry-name", type=str, default="__default__", help="")
    args = parser.parse_args()
    return args


def get_config_path() -> pathlib.Path:
    """
    Return the path of the config file, next to the script or its symlink target.
    """
    script_path = pathlib.Path(__file__)
    candidate_paths = []
    for candidate_path in (
        script_path.absolute().parent.joinpath(CONFIG_FILENAME),
        script_path.resolve().parent.joinpath(CONFIG_FILENAME),
    ):
        if candidate_path not in candidate_paths:
            candidate_paths.append(candidate_path)

    for candidate_path in candidate_paths:
        if candidate_path.is_file():
            return candidate_path

    candidate_paths_str = ", ".join(f"'{path}'" for path in candidate_paths)
    raise FileNotFoundError(
        f"Config file not found, expected one of: {candidate_paths_str} "
        f"(see '{CONFIG_FILENAME}.default' for an example)"
    )


def main() -> None:
    args = get_args()

    # read config
    config_path = get_config_path()
    config = configparser.ConfigParser()
    read_paths = config.read(filenames=config_path)
    if len(read_paths) == 0:
        raise RuntimeError(f"Could not read config file '{config_path}'")
    if args.entry_name not in config.sections():
        entry_names_str = ", ".join(f"'{name}'" for name in config.sections())
        raise ValueError(
            f"Entry '{args.entry_name}' not found in config file '{config_path}', "
            f"expected one of: {entry_names_str}"
        )
    entry = config[args.entry_name]

    # get code from yubikey (stderr is not captured, so touch prompts stay visible)
    ykman_command = [
        "ykman",
        f"--device={entry['device']}",
        "oath",
        "accounts",
        "code",
        f"{entry['issuer']}:{entry['name']}",
    ]
    print(shlex.join(ykman_command))
    ykman_result = subprocess.run(args=ykman_command, stdout=subprocess.PIPE, text=True)
    if ykman_result.returncode != 0:
        raise RuntimeError(f"ykman failed with exit code {ykman_result.returncode}")
    ykman_lines = ykman_result.stdout.splitlines()
    if (len(ykman_lines) == 0) or (ykman_lines[0].strip() == ""):
        raise RuntimeError("ykman returned no code (no matching account?)")
    code = ykman_lines[0].split()[-1]

    # copy code to primary selection
    xsel_result = subprocess.run(
        args=["xsel", "--input", "--primary", "--selectionTimeout", "30000"],
        input=code,
        text=True,
    )
    if xsel_result.returncode != 0:
        raise RuntimeError(f"xsel failed with exit code {xsel_result.returncode}")
    print("Done")


if __name__ == "__main__":
    main()
