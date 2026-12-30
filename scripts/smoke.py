#!/usr/bin/env python3
"""Installs the release APK on a running emulator, unlocks it and opens the demo shop."""
import re
import subprocess
import sys
import time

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
    if "Set up my shop" not in screen():
        adb("shell", "input", "text", PIN)
        adb("shell", "input", "keyevent", "66")
        time.sleep(3)


result = adb("install", "-r", sys.argv[1])
print(result)
if "Success" not in result:
    sys.exit("Install failed")
adb("shell", "locksettings", "set-pin", PIN)
adb("shell", "am", "start", "-W", "-n", f"{APP}/.MainActivity")
time.sleep(8)
wait("Set up my shop", 120, enter_pin)
tap("Try a demo shop")
wait("Meadow Dairy")
tap("Records")
wait("Est. gross profit")
print("The app opens, unlocks with the phone PIN and reads its database.")
