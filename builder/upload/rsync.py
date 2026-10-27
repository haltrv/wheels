"""Upload plugin rsync."""

from pathlib import Path

from builder.utils import run_command


def upload(local: Path, remote: str) -> None:
    """Upload wheels from folder to remote rsync server."""
    run_command(
        f"rsync --human-readable --progress --checksum --ignore-existing --ignore-missing-args "
        f"{remote}/musllinux-index/*.whl {remote}/musllinux-index/*.whl.metadata "
        f"{local}/musllinux-index/ || true",
    )
    run_command(
        f"rsync --human-readable --recursive --links --progress --checksum "
        f"{local}/* "
        f"{remote}/",
    )
