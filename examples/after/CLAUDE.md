# Loyalty campaign templates (Example Retail Co.)

Email, SMS and push templates for the loyalty programme, plus segment SQL.

## Commands

- Check one template: `python3 scripts/check_templates.py <file>`. Run it after every template edit.

## Data facts

- Loyalty tiers in the data are `BRZ`, `SLV` and `GLD`, not the full names.
- `points_balance` is updated overnight, so it can be up to 24 hours old.
- `segments/legacy/` looks unused, but the birthday campaign still reads from it.
