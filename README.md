# Śrīmad-Bhāgavatam Omarchy Plugin

An interactive desktop bar widget and panel for exploring all **12 Cantos**, **335 Chapters**, and **13,000 Verses** of **Śrīmad-Bhāgavatam** directly in the Omarchy Linux desktop shell.

## Features
- **Bar Widget**: Shows `📚 SB` on your Omarchy bar.
- **Low Memory Footprint**: Uses dynamic per-canto lazy loading (`Canto_1.js` ... `Canto_12.js`) so memory is only consumed for the active Canto.
- **Selectors**:
  - **Canto Selector**: Switch between all 12 Cantos with Sanskrit & English titles.
  - **Chapter Selector**: Dynamic chapter list per Canto.
  - **Verse Selector & Navigation**: Quick prev (`◀`), next (`▶`), and random (`🎲`) navigation across all 13,000 verses.
- **Detailed Card View**:
  - Sanskrit Devanagari verse
  - IAST Roman transliteration
  - **सरल लिप्यंतरण** (phonetic breakdown)
  - Speaker identification in English and Hindi
  - Word-for-word synonyms
  - Full English translation
  - Complete purport / commentary by Śrīla Prabhupāda
  - Simplified ELI5 summary

## Enabling in Omarchy
```bash
omarchy plugin enable srimad-bhagavatam
```

To toggle via CLI or shortcut:
```bash
omarchy-shell srimad-bhagavatam toggle
```
