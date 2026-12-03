# Harbor RL Submission — SHABD (@sanu)

## 1. Loom Walkthrough Video
- **Video URL:** [Watch 5-Minute Walkthrough](https://www.loom.com/share/40e2d23abe97499391a742b6cf9bb8bc)

## 2. Task & Calibration Summary
- **Bug 1 (Easy):** CLI accepts `--csv` instead of required `--input`.
- **Bug 2 (Medium):** `PENDING` rows are counted as valid.
- **Bug 3 (Hard):** Duplicate `tx_id` keeps first row instead of latest timezone-normalized timestamp.
- **Calibration Scores:** `nop` = `0.00` | `oracle` (`solve.sh`) = `1.00` | Partial `oracle` (Bug1+2 only) = `0.50` | `hack.sh` = `0.00`

## 3. Ablation & RL Advantage Table (`terminus-2`, `k=3`)

| Run | Change Tested | Trial 1 (Binary / Dense) | Trial 2 (Binary / Dense) | Trial 3 (Binary / Dense) | Mean Binary | Mean Dense | Binary Advantage | Dense Advantage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Run 1: Baseline** | Original 3-bug task | `? / ?` | `? / ?` | `? / ?` | `?` | `?` | `?, ?, ?` | `?, ?, ?` |
| **Run 2: Ablation** | `<your one change>` | `? / ?` | `? / ?` | `? / ?` | `?` | `?` | `?, ?, ?` | `?, ?, ?` |

## 4. Trajectory Forensics
- **Where the Agent Failed in Run 1:** `<2-3 sentences>`
- **Ablation Hypothesis & Result:** `<2-3 sentences>`

## 5. Dense Reward & Anti-Cheat Design
- **My Dense Reward Weights:** Bug1=0.20, Bug2=0.30, Bug3=0.50. Harder bug gets more weight so learning signal focuses on the edge case.
- **How hack.sh cheated & how I blocked it:** hack hardcodes JSON; verifier uses randomized CSV amounts so hardcoded output fails.
- **Remaining Reward-Hacking Risk:** `<1-2 sentences>`

## 6. AI Tool Workflow
- **AI Tool & Model Used:** Cursor
- **How I Avoided Prompt Leakage:** Used AI for environment/solution code help; wrote instruction.md without naming bug locations.
