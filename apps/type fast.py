import tkinter as tk
import time

# =========================
# CORE TYPING LESSONS
# =========================

LESSONS = [
    ("Print text", "echo hello world",
     "Displays text in the terminal."),

    ("Clear screen", "cls",
     "Clears the terminal screen."),

    ("Pause", "pause",
     "Waits for a key press."),

    ("Window title", "title core system",
     "Changes the terminal window title."),

    ("Terminal color", "color 0d",
     "Changes the terminal colors."),

    ("Variable", "set name=core",
     "Creates a variable."),

    ("Display variable", "echo %name%",
     "Displays the value of a variable."),

    ("User input", "set /p name=enter name:",
     "Asks the user for input."),

    ("Choice", "choice /c 123 /n",
     "Lets the user choose 1, 2 or 3."),

    ("Condition", "if %name%==core goto menu",
     "Compares two values."),

    ("Go to label", "goto menu",
     "Jumps to a label."),

    ("Label", ":menu",
     "Creates a label."),

    ("Create folder", "mkdir system",
     "Creates a folder."),

    ("Change directory", "cd system",
     "Changes the current directory."),

    ("Loop", "for %%i in (1 2 3) do echo %%i",
     "Repeats a command."),

    ("Call script", "call system.bat",
     "Runs another Batch script."),

    ("Exit", "exit /b",
     "Exits the current Batch script.")
]

# =========================
# COLORS
# =========================

BG = "#101018"
PANEL = "#1b1b2b"
PURPLE = "#b28aff"
GREEN = "#65e6a0"
RED = "#ff667d"
WHITE = "#eeeeff"
GRAY = "#88889f"

# =========================
# MAIN WINDOW
# =========================

root = tk.Tk()
root.title("CORE | Batch Typing Trainer")
root.geometry("900x540")
root.minsize(700, 480)
root.configure(bg=BG)

index = 0
start_time = None
mistakes = 0
keystrokes = 0
finished = False

def label(parent, text, size, color=WHITE, bg=BG):
    return tk.Label(
        parent,
        text=text,
        font=("Consolas", size),
        fg=color,
        bg=bg
    )

# =========================
# HEADER
# =========================

label(
    root,
    "CORE / TYPING ACADEMY",
    24,
    PURPLE
).pack(pady=18)

lesson_label = label(root, "", 16)
lesson_label.pack()

description = label(root, "", 12, GRAY)
description.pack(pady=8)

# =========================
# COMMAND DISPLAY
# =========================

display = tk.Text(
    root,
    height=3,
    bg=PANEL,
    fg=WHITE,
    font=("Consolas", 19),
    relief="flat",
    wrap="word",
    padx=15,
    pady=12,
    takefocus=False
)

display.pack(fill="x", padx=35, pady=12)

display.tag_configure("correct", foreground=GREEN)
display.tag_configure("wrong", foreground=RED)
display.tag_configure("remaining", foreground=GRAY)
display.config(state="disabled")

# =========================
# TYPING INPUT
# =========================

entry = tk.Entry(
    root,
    font=("Consolas", 18),
    bg=PANEL,
    fg=WHITE,
    insertbackground=PURPLE,
    relief="flat"
)

entry.pack(fill="x", padx=35, ipady=12, pady=8)

# =========================
# LIVE STATISTICS
# =========================

stats = label(
    root,
    "WPM: 0    Accuracy: 100%",
    15,
    PURPLE
)

stats.pack(pady=12)

progress = tk.Canvas(
    root,
    height=8,
    bg=PANEL,
    highlightthickness=0
)

progress.pack(fill="x", padx=35, pady=8)

# =========================
# FUNCTIONS
# =========================

def load_lesson():
    global start_time, mistakes
    global keystrokes, finished

    start_time = None
    mistakes = 0
    keystrokes = 0
    finished = False

    entry.config(state="normal")
    entry.delete(0, tk.END)

    name, target, desc = LESSONS[index]

    lesson_label.config(
        text=f"Lesson {index + 1}/{len(LESSONS)}: {name}"
    )

    description.config(text=desc, fg=GRAY)

    stats.config(
        text="WPM: 0    Accuracy: 100%"
    )

    next_button.config(state="disabled")

    render()
    entry.focus_set()


def render():
    target = LESSONS[index][1].lower()
    typed = entry.get().lower()

    display.config(state="normal")
    display.delete("1.0", tk.END)

    for i, char in enumerate(target):
        tag = "remaining"

        if i < len(typed):
            if typed[i] == char:
                tag = "correct"
            else:
                tag = "wrong"

        display.insert(tk.END, char, tag)

    display.config(state="disabled")

    progress.delete("all")

    width = progress.winfo_width()
    fraction = min(len(typed) / len(target), 1)

    progress.create_rectangle(
        0, 0,
        width * fraction, 8,
        fill=PURPLE,
        outline=""
    )


def on_key(event):
    global start_time, mistakes, keystrokes

    if finished:
        return

    target = LESSONS[index][1].lower()
    typed = entry.get().lower()

    if event.char and event.char.isprintable():

        if start_time is None:
            start_time = time.monotonic()

        keystrokes += 1
        pos = len(typed)

        # Ignore capitalization
        if pos >= len(target) or event.char.lower() != target[pos]:
            mistakes += 1

    root.after_idle(update_stats)


def update_stats():
    global finished

    if finished:
        return

    typed = entry.get().lower()
    target = LESSONS[index][1].lower()

    render()

    if start_time is not None:

        elapsed = max(time.monotonic() - start_time, 0.1)

        correct = sum(
            a == b for a, b in zip(typed, target)
        )

        wpm = round((correct / 5) / (elapsed / 60))

        accuracy = round(
            100 * (keystrokes - mistakes)
            / max(keystrokes, 1)
        )

        stats.config(
            text=f"WPM: {wpm}    Accuracy: {accuracy}%"
        )

    # Complete lesson without requiring capitals
    if typed == target:

        finished = True
        entry.config(state="disabled")

        next_button.config(state="normal")

        description.config(
            text="Lesson completed!",
            fg=GREEN
        )


def next_lesson():
    global index

    index = (index + 1) % len(LESSONS)
    load_lesson()


# =========================
# BUTTONS
# =========================

buttons = tk.Frame(root, bg=BG)
buttons.pack(pady=12)

retry_button = tk.Button(
    buttons,
    text="Retry",
    command=load_lesson,
    bg=PANEL,
    fg=WHITE,
    font=("Consolas", 13),
    padx=20,
    pady=8
)

retry_button.pack(side="left", padx=8)

next_button = tk.Button(
    buttons,
    text="Next lesson",
    command=next_lesson,
    bg=PURPLE,
    fg=BG,
    font=("Consolas", 13),
    padx=20,
    pady=8
)

next_button.pack(side="left", padx=8)

# =========================
# START TRAINER
# =========================

entry.bind("<KeyPress>", on_key)

load_lesson()

root.mainloop()