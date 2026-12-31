#!/usr/bin/env python3
"""Installs the release APK on a running emulator, unlocks it and opens the demo shop."""
import re
import subprocess
import sys
import time

from license_key import lifetime_key

APP = "com.milkyway.milky_way"
PIN = "1234"


def adb(*args):
    done = subprocess.run(["adb", *args], capture_output=True, text=True, timeout=120)
    return done.stdout + done.stderr


def screen():
    adb("shell", "rm", "-f", "/sdcard/ui.xml")
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    return adb("shell", "cat", "/sdcard/ui.xml")


def wait(pattern, seconds=60, before=None):
    end = time.time() + seconds
    text = ""
    while time.time() < end:
        if before:
            before()
        text = screen()
        found = re.search(pattern, text)
        if found:
            print("Seen:", pattern)
            return text
        time.sleep(2)
    print("On screen:", re.findall(r'(?:text|content-desc)="([^"]+)"', text))
    log = adb("logcat", "-d").splitlines()
    print("\n".join([x for x in log if re.search(r"flutter|AndroidRuntime|Biometric|local_?auth|milky", x, re.I)][-150:]))
    sys.exit(f"Did not see {pattern}")


def tap(label):
    text = wait(label)
    node = next(n for n in re.findall(r"<node[^>]*>", text) if re.search(label, n))
    a, b, c, d = map(int, re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', node).groups())
    adb("shell", "input", "tap", str((a + c) // 2), str((b + d) // 2))


def enter_pin():
    # Until the shop shows, the phone's own PIN prompt has the focus.
    if "Phone code" not in screen():
        adb("shell", "input", "text", PIN)
        adb("shell", "input", "keyevent", "66")
        time.sleep(3)


def failures():
    lines = adb("logcat", "-d", "-s", "flutter").splitlines()
    return [x for x in lines if " flutter " in x]


result = adb("install", "-r", sys.argv[1])
print(result)
if "Success" not in result:
    sys.exit("Install failed")
# A common phone size; the default test device is tiny.
adb("shell", "wm", "size", "1080x2340")
adb("shell", "wm", "density", "420")
adb("shell", "locksettings", "set-pin", PIN)

# A lock that fails only sometimes still shuts a shopkeeper out: start cold often.
bad = 0
for attempt in range(8):
    adb("shell", "am", "force-stop", APP)
    adb("logcat", "-c")
    adb("shell", "am", "start", "-W", "-n", f"{APP}/.MainActivity")
    time.sleep(4 if attempt % 2 else 8)
    adb("shell", "input", "text", PIN)
    adb("shell", "input", "keyevent", "66")
    time.sleep(4)
    text = screen()
    ok = "Phone code" in text
    print("Cold start", attempt + 1, "ok" if ok else re.findall(r'(?:text|content-desc)="([^"]+)"', text))
    print("\n".join(failures()))
    if "Milky Way unlock failed" in "\n".join(failures()):
        bad += 1
if bad:
    sys.exit(f"Unlock failed on {bad} of 8 cold starts")

text = wait("Phone code", 60, enter_pin)
phone = re.search(r"\b[0-9A-Z]{4}-[0-9A-Z]{4}\b", text).group()
with open(sys.argv[2], "rb") as f:
    key = lifetime_key(f.read(), phone)
tap("android.widget.EditText")
time.sleep(2)
adb("shell", "input", "text", key)
adb("shell", "input", "keyevent", "111")
time.sleep(2)
tap("Activate")
wait("Set up my shop")
tap("Try a demo shop")
wait("Meadow Dairy")
tap("Records")
wait("Total sales")
print("The app opens, unlocks with the phone PIN and reads its database.")
