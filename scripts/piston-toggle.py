# /// script
# dependencies = [
#   "mido",
#   "python-rtmidi",
# ]
# ///
"""Poor man's thumb piston: the top key of the Keystation (note 96) alternates
between GrandOrgue General 1 and General 2.

Creates a virtual MIDI device 'Piston Toggle' that sends note 1 (General 1)
or note 2 (General 2) on channel 1. GrandOrgue maps those to the generals and
ignores note 96 on the manuals. Transport buttons for General 1/2 (notes 93/94)
keep the toggle in sync, so the next press always goes to the *other* one.
"""

import sys
import time

import mido

TOGGLE_KEY = 96  # highest key on Keystation 61
TRANSPORT_SYNC = {93: 0, 94: 1}  # transport notes already mapped to General 1/2
OUT_NOTES = [1, 2]  # virtual-port notes -> General 1, General 2


def find_port(want_transport):
    for n in mido.get_input_names():
        if "Keystation" in n and ("Transport" in n) == want_transport:
            return n
    return None


def wait_for_keyboard():
    print("Waiting for Keystation to connect", end="")
    while not find_port(False):
        sys.stdout.write(".")
        sys.stdout.flush()
        time.sleep(2)
    print()
    return find_port(False), find_port(True)


def is_note_on(msg):
    return msg.type == "note_on" and msg.velocity > 0


def main():
    # Create the virtual device first so GrandOrgue finds it at startup.
    with mido.open_output("Piston Toggle", virtual=True) as out:
        print("Virtual MIDI device 'Piston Toggle' ready. Ctrl-C to stop.")
        keys_name, transport_name = wait_for_keyboard()
        print(f"Connected to: {keys_name}")
        current = None  # index of the general last engaged

        inports = [mido.open_input(keys_name)]
        if transport_name:
            inports.append(mido.open_input(transport_name))

        try:
            while True:
                for port in inports:
                    for msg in port.iter_pending():
                        if not is_note_on(msg):
                            continue
                        if port.name == transport_name:
                            if msg.note in TRANSPORT_SYNC:
                                current = TRANSPORT_SYNC[msg.note]
                            continue
                        if msg.note != TOGGLE_KEY:
                            continue
                        current = 0 if current != 0 else 1
                        note = OUT_NOTES[current]
                        out.send(mido.Message("note_on", note=note, velocity=127))
                        out.send(mido.Message("note_off", note=note, velocity=0))
                        print(f"General {current + 1}")
                time.sleep(0.003)
        except KeyboardInterrupt:
            print("\nStopping.")
        finally:
            for p in inports:
                p.close()


if __name__ == "__main__":
    main()
