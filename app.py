from flask import Flask, render_template, request
import subprocess
import os

app = Flask(__name__)

# For local + Docker deployment
# In Docker, Racket will be installed globally, so "racket" works.
RACKET_PATH = os.environ.get("RACKET_PATH", "racket")


@app.route("/", methods=["GET", "POST"])
def home():
    mode = None
    result = None
    extra = None
    count = None
    steps = []
    values = {}
    pascal_rows = []
    error = None

    if request.method == "POST":
        mode = request.form.get("mode")

        try:
            if mode == "mult":
                a = request.form.get("a", "")
                b = request.form.get("b", "")
                values = {"a": a, "b": b}
                command = [RACKET_PATH, "backend.rkt", "mult", a, b]

            elif mode == "quotient":
                n = request.form.get("n", "")
                d = request.form.get("d", "")
                values = {"n": n, "d": d}
                command = [RACKET_PATH, "backend.rkt", "quotient", n, d]

            elif mode == "pascal":
                n = request.form.get("n", "")
                values = {"n": n}
                command = [RACKET_PATH, "backend.rkt", "pascal", n]

            elif mode == "powerset":
                n = request.form.get("n", "")
                values = {"n": n}
                command = [RACKET_PATH, "backend.rkt", "powerset", n]

            else:
                error = "Invalid mode selected."
                command = None

            if command:
                scheme_result = subprocess.run(
                    command,
                    capture_output=True,
                    text=True,
                    timeout=10
                )

                if scheme_result.returncode != 0:
                    error = scheme_result.stderr.strip() or "Racket program failed."
                else:
                    output = scheme_result.stdout.strip().split("\n")

                    if mode == "pascal":
                        for line in output:
                            if "|" in line:
                                row_part, sum_part = line.split("|", 1)

                                row_values = (
                                    row_part
                                    .replace("(", "")
                                    .replace(")", "")
                                    .split()
                                )

                                row_sum = sum_part.replace("sum =", "").strip()

                                pascal_rows.append({
                                    "values": row_values,
                                    "sum": row_sum
                                })

                        steps = [
                            "Start with row 0: (1)",
                            "To build the next row, keep 1 at the beginning and end.",
                            "Every middle number is made by adding two neighboring numbers above it.",
                            "Example: (1 3 3 1) becomes (1 4 6 4 1).",
                            "This recursive process repeats until the requested row is reached."
                        ]

                        result = "Pascal Triangle Generated"

                    elif mode == "powerset":
                        result = output[0] if len(output) > 0 else ""
                        extra = output[1] if len(output) > 1 else ""
                        count = output[2] if len(output) > 2 else ""
                        steps = output[3:] if len(output) > 3 else []

                    else:
                        result = output[0] if len(output) > 0 else ""
                        steps = output[1:] if len(output) > 1 else []

        except subprocess.TimeoutExpired:
            error = "The Racket program took too long to respond."

        except FileNotFoundError:
            error = "Racket was not found. Make sure Racket is installed or Docker installed it correctly."

        except Exception as e:
            error = f"Something went wrong: {str(e)}"

    return render_template(
        "index.html",
        mode=mode,
        result=result,
        extra=extra,
        count=count,
        steps=steps,
        values=values,
        pascal_rows=pascal_rows,
        error=error
    )


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)