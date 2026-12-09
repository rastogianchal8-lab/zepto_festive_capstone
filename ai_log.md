# AI Log: Zepto Festive Demand Plan

## 1. Prompt used (Task / Context / Constraints / Format)

Task: Write a decision memo for a quick-commerce category manager.
Context: Zepto festive demand plan. Use ONLY the numbers in the table I pasted. Do not calculate or add any number.
Constraints: Maximum 250 words in the four sections Headline, Context, Insight, Recommendation. Then a separate section called Limitations with at least 3 limits, and write "cause unknown" where the cause is not known. No hype words. Each recommendation starts with a verb and names an owner role and a due date. The Context must name the benchmark (committed units against planned units) and the stock-out rates for Festive and Regular.
Format: Markdown with these headings.

The table pasted with the prompt held only numbers I had already checked in my own SQL, Python and spreadsheet work: stock-out incidence, planned and committed totals, category gaps, cover probability and top-up units for the 8 focus SKUs, and the shape_flag result.

## 2. Problems found in the AI's first draft, and the prompt fix

Problem 1: The hold-back check was missing from the Insight. The brief asks the Insight to say what the hold-back check says about the method's accuracy. The first draft did not mention it.
Prompt fix: I added to the Constraints that the Insight must cover three things: which SKUs and categories carry the risk, what the hold-back check says about accuracy, and what shape_flag says.

Problem 2: The hold-back claim was vague and wrong. My table said the gaps were "within about 3%", but my own 05_holdback.sql output shows -3.37%, which is larger than 3%. The table row was too loose, and the draft could not be trusted on this point.
Prompt fix: I replaced the table row with the exact figures from my output (-3.37, -2.77, -1.15 and +2.12 for the four categories, weeks 85 to 88 against a baseline from clean weeks 73 to 84). I added to the Constraints: "State the hold-back result as the exact range of avg_gap_pct values in the table. Do not summarise it as 'within about X percent'." I also corrected the same wrong comment in my own 05_holdback.sql.

## 3. Validation note

Title: Festive cover plan decision memo (docs/decision_memo.md)

Sources: sku_plan.csv and focus_weeks.csv (exported from my SQL), zepto_festive_workbook.xlsx (Plan, Category View, Focus Weeks and Focus Stats tabs), the output of 05_holdback.sql, python_check_output.txt, and the project brief.

AI usage: I used Claude in chat to draft the wording of the memo from my table of verified numbers. It did not calculate or recompute any figure. I also used Claude during the project for step-by-step guidance on the tools (Git, VS Code, Google Sheets) and for help with SQL, Python and formula wording, which I typed, ran and checked myself. When some of my Google Sheets formulas were wrong or had errors, Google Gemini inside Google Sheets helped me fix them. All the figures come from my own queries, scripts and spreadsheet, and I compared them against the checks in the brief.

Manual checks performed: I compared every cover probability, status and top-up figure in the memo with my Focus Stats sheet. I compared the category gaps with my Category View pivot. I ran 05_holdback.sql again and compared the four gap values with the memo. I checked the stock-out incidence (22.5% and 6.01%) against python_check_output.txt. I checked the SKU names against the Focus Stats sheet.

Changes made: I rewrote the hold-back sentence to give the exact range (-3.37% to +2.12%). I corrected a wrong comment in 05_holdback.sql. I shortened the Insight to keep the first four sections under 250 words.

Analysis limits: The data is generated, so real festive demand may differ. The cause of the festive stock-outs is unknown from this data. Cover probability assumes a normal spread of demand and uses only the clean weeks of each SKU. Only 8 of 20 SKUs were tested. The owner roles and due dates in the Recommendation are placeholders I chose, not taken from data.