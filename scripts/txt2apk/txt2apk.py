"""
txt2apk - Convert a plain-text flashcard file into an Anki .apkg package.

Usage:
    txt2apk statistics.txt
    txt2apk statistics.txt --deck "Statistics::Linear Regression"

Supported input formats (blank lines and '# comments' are safely ignored):
    1. Alternating lines:
       What is the F-statistic?
       It tests whether at least one predictor is related to the response.

    2. Inline arrow-separated lines:
       - What is the F-statistic?→It tests whether at least one predictor is related to the response.
"""

import argparse
import html
import sys
import zlib
from pathlib import Path
from typing import List, Tuple

import genanki

# Fixed 32-bit model ID for the standard Basic card template
BASIC_MODEL_ID = 1607392319


def deterministic_id(seed_text: str) -> int:
    """Generate a consistent positive 31-bit integer ID from a string."""
    # Ensure ID is >= 1_000_000_000 to avoid colliding with Anki's built-in IDs
    return 1_000_000_000 + (zlib.crc32(seed_text.encode("utf-8")) % 1_000_000_000)


def parse_cards(raw_text: str) -> List[Tuple[str, str]]:
    """
    Parse raw text into a list of (question, answer) tuples.
    Ignores blank lines and lines starting with '#'.
    """
    # Strip whitespace and filter out blank lines and comments
    lines = [
        line.strip()
        for line in raw_text.splitlines()
        if line.strip() and not line.lstrip().startswith("#")
    ]

    if not lines:
        raise ValueError("Input file contains no valid flashcard lines.")

    cards: List[Tuple[str, str]] = []
    idx = 0

    while idx < len(lines):
        current = lines[idx]

        # Support single-line '- Question→Answer' or 'Question→Answer' entries
        if "→" in current:
            cleaned = current.lstrip("-").strip()
            question, answer = cleaned.split("→", 1)
            question, answer = question.strip(), answer.strip()
            if not question or not answer:
                raise ValueError(f"Malformed arrow entry near: '{current}'")
            cards.append((question, answer))
            idx += 1
        else:
            # Standard alternating-line format: current line = Question, next line = Answer
            if idx + 1 >= len(lines):
                raise ValueError(
                    f"Odd number of alternating lines: missing answer for question '{current}'."
                )
            next_line = lines[idx + 1]
            if "→" in next_line:
                raise ValueError(
                    f"Unexpected '→' on answer line '{next_line}' following question '{current}'."
                )
            cards.append((current, next_line))
            idx += 2

    return cards


def build_apkg(input_path: Path, output_path: Path, deck_name: str) -> int:
    """Create an Anki .apkg file from input_path and return the number of cards written."""
    raw_text = input_path.read_text(encoding="utf-8")
    cards = parse_cards(raw_text)

    # Define standard Anki Basic note type
    basic_model = genanki.Model(
        BASIC_MODEL_ID,
        "Basic",
        fields=[{"name": "Front"}, {"name": "Back"}],
        templates=[
            {
                "name": "Card 1",
                "qfmt": "{{Front}}",
                "afmt": '{{FrontSide}}<hr id="answer">{{Back}}',
            }
        ],
    )

    # Derive a unique, deterministic deck ID from the deck name so different files don't collide
    deck = genanki.Deck(deterministic_id(deck_name), deck_name)

    for question, answer in cards:
        note = genanki.Note(
            model=basic_model,
            fields=[html.escape(question), html.escape(answer)],
            # Deterministic note GUID lets Anki update cards in place if re-imported
            guid=genanki.guid_for(deck_name, question),
        )
        deck.add_note(note)

    genanki.Package(deck).write_to_file(str(output_path))
    return len(cards)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Convert {base name}.txt into {base name}.apkg for Anki."
    )
    parser.add_argument(
        "input_file",
        type=Path,
        help="Path to the input .txt file (e.g., notes.txt)",
    )
    parser.add_argument(
        "-d",
        "--deck",
        type=str,
        default=None,
        help="Custom Anki deck name (defaults to the input file's base name)",
    )
    args = parser.parse_args()

    input_path: Path = args.input_file
    if not input_path.is_file():
        print(f"Error: File not found: {input_path}", file=sys.stderr)
        sys.exit(1)

    # Automatically map {base name}.txt -> {base name}.apkg
    output_path: Path = input_path.with_suffix(".apkg")
    deck_name: str = args.deck if args.deck else input_path.stem

    try:
        card_count = build_apkg(input_path, output_path, deck_name)
        print(f"Success: Created '{output_path}' ({card_count} cards) in deck '{deck_name}'.")
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()

