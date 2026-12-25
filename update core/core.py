
import json
import os
import shutil
import tempfile
import urllib.error
import urllib.request
import zipfile
from pathlib import Path

# ==================================================
# CORE OS - INSTALLER / UPDATER
# ==================================================

OWNER = "fahadoooov2991-cloud"
REPO = "core"
BRANCH = "main"

INSTALL_DIR = Path.home() / "Documents" / "CORE"
VERSION_FILE = ".core_version"

API_URL = f"https://api.github.com/repos/{OWNER}/{REPO}/commits/{BRANCH}"
ZIP_URL = f"https://codeload.github.com/{OWNER}/{REPO}/zip/refs/heads/{BRANCH}"

# ANSI COLORS
RESET = "\033[0m"
PURPLE = "\033[95m"
CYAN = "\033[96m"
GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
WHITE = "\033[97m"
GRAY = "\033[90m"


def status(message, result="OK"):
    colors = {
        "OK": GREEN,
        "ERROR": RED,
        "UPDATE": YELLOW,
        "INFO": CYAN,
    }

    color = colors.get(result, WHITE)
    print(f"{color}[ {result:^6} ] {message}{RESET}")


def logo():
    os.system("cls")
    print(PURPLE + r"""
   ______ ____  ______
  / ____// __ \/ ____/
 / /    / / / / __/
/ /___ / /_/ / /___
\____/ \____/_____/

""" + RESET)

    print(CYAN + r"""
  ==========================================
             C O R E   I N S T A L L E R
  ==========================================
""" + RESET)


def request_bytes(url):
    request = urllib.request.Request(
        url,
        headers={
            "User-Agent": "CORE-OS-Updater",
            "Accept": "application/vnd.github+json",
        },
    )

    with urllib.request.urlopen(request, timeout=30) as response:
        return response.read()


def get_latest_version():
    data = json.loads(request_bytes(API_URL).decode("utf-8"))
    return data["sha"]


def read_installed_version():
    version_path = INSTALL_DIR / VERSION_FILE

    if not version_path.is_file():
        return None

    return version_path.read_text(encoding="utf-8").strip() or None


def safe_extract(zip_path, destination):
    destination_resolved = destination.resolve()

    with zipfile.ZipFile(zip_path, "r") as archive:
        for member in archive.infolist():

            target = (destination / member.filename).resolve()

            if (
                target != destination_resolved
                and destination_resolved not in target.parents
            ):
                raise RuntimeError(
                    f"Unsafe archive path: {member.filename}"
                )

            archive.extract(member, destination)

            # Display real folder and file names.
            parts = Path(member.filename).parts[1:]

            if parts:
                display_name = "CORE/" + "/".join(parts)
                status(display_name)


def install_or_update(latest_version):

    INSTALL_DIR.parent.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(
        prefix="core-update-",
        dir=INSTALL_DIR.parent
    ) as temp_name:

        temp_dir = Path(temp_name)

        zip_path = temp_dir / "core.zip"
        extracted_dir = temp_dir / "extracted"
        staged_dir = temp_dir / "CORE-new"
        old_dir = temp_dir / "CORE-old"

        print()
        status("Downloading GitHub repository", "INFO")

        zip_path.write_bytes(request_bytes(ZIP_URL))

        status("Download complete")

        extracted_dir.mkdir()

        print()
        status("Extracting repository", "INFO")

        safe_extract(zip_path, extracted_dir)

        roots = [
            item for item in extracted_dir.iterdir()
            if item.is_dir()
        ]

        if len(roots) != 1:
            raise RuntimeError("Unexpected GitHub ZIP layout.")

        print()
        status("Preparing CORE installation", "INFO")

        shutil.copytree(roots[0], staged_dir)

        # Preserve user data.
        for folder in ("userdata", "backup", "appdata"):

            old_folder = INSTALL_DIR / folder
            new_folder = staged_dir / folder

            if old_folder.is_dir():

                status(f"Preserving CORE/{folder}/", "INFO")

                shutil.copytree(
                    old_folder,
                    new_folder,
                    dirs_exist_ok=True
                )

        (staged_dir / VERSION_FILE).write_text(
            latest_version,
            encoding="utf-8"
        )

        print()
        status("Installing CORE directory", "INFO")

        had_old_install = INSTALL_DIR.exists()

        try:

            if had_old_install:
                INSTALL_DIR.rename(old_dir)

            staged_dir.rename(INSTALL_DIR)

        except Exception:

            if INSTALL_DIR.exists() and old_dir.exists():
                shutil.rmtree(INSTALL_DIR, ignore_errors=True)

            if old_dir.exists() and not INSTALL_DIR.exists():
                old_dir.rename(INSTALL_DIR)

            raise

        status(str(INSTALL_DIR))
        status("Installation completed")


def find_system_file():

    candidates = [
        INSTALL_DIR / "system" / "system.bat",
        INSTALL_DIR / "system.bat",
    ]

    for candidate in candidates:

        if candidate.is_file():
            return candidate

    return None


def launch_core():

    status("Checking startup files", "INFO")

    system_file = find_system_file()

    if system_file is None:

        status("system.bat was not found", "ERROR")
        print("Add system/system.bat to your GitHub repository.")
        return

    status(str(system_file))
    status("Starting CORE OS")

    os.startfile(str(system_file))


def main():

    logo()

    print(WHITE + f"\n Install location: {INSTALL_DIR}\n" + RESET)

    try:

        status("Connecting to GitHub", "INFO")

        latest_version = get_latest_version()

        status("GitHub connection successful")

        status("Checking CORE version", "INFO")

        installed_version = read_installed_version()

        if installed_version == latest_version:

            status("CORE is already up to date")

            print(f"\n Version: {latest_version[:12]}")

            choice = input("\n Launch CORE? (y/n): ").lower()

            if choice == "y":
                launch_core()

            return

        if installed_version is None:

            status("CORE is not installed", "INFO")

            print(f" Available version: {latest_version[:12]}")

            prompt = " Install CORE now? (y/n): "

        else:

            status("New CORE update found", "UPDATE")

            print(f" Installed: {installed_version[:12]}")
            print(f" Available: {latest_version[:12]}")

            print("\n Old system files will be replaced.")
            print(" userdata/, backup/, appdata/ will be preserved.")

            prompt = " Update CORE now? (y/n): "

        if input("\n" + prompt).lower() != "y":

            status("Operation cancelled", "INFO")
            return

        print()

        status("Creating CORE directory", "INFO")

        INSTALL_DIR.parent.mkdir(parents=True, exist_ok=True)

        install_or_update(latest_version)

        print()
        print(CYAN + "=" * 50 + RESET)
        print(GREEN + "           CORE BOOT COMPLETE" + RESET)
        print(CYAN + "=" * 50 + RESET)

        choice = input("\n Launch CORE now? (y/n): ").lower()

        if choice == "y":
            launch_core()

    except urllib.error.HTTPError as error:

        status(f"GitHub HTTP error: {error.code}", "ERROR")

    except urllib.error.URLError as error:

        status("Could not connect to GitHub", "ERROR")
        status(str(error.reason), "ERROR")

    except Exception as error:

        status(str(error), "ERROR")

    input("\nPress ENTER to close...")


if __name__ == "__main__":
    main()
