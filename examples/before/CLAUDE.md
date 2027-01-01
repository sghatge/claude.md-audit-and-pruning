# CLAUDE.md

You are an expert CRM developer with 20 years of experience in email marketing.
Think step by step. Be thorough. Take a deep breath before you answer.

## About this project

This repository holds the email, SMS and push templates for the loyalty programme
of Example Retail Co. Loyalty programmes reward customers for buying again.
Good email marketing is important because it drives revenue and retention.

## Folder structure

- `templates/` has the templates
- `templates/email/` has the email templates
- `templates/sms/` has the SMS templates
- `templates/push/` has the push templates
- `segments/` has the SQL files for the segments
- `scripts/` has the scripts
- `tests/` has the tests
- `README.md` is the readme

## General rules

- Write clean, readable code
- Use meaningful variable names
- IMPORTANT: DO NOT HALLUCINATE
- Always double-check your work
- Be careful when you edit files
- Never make assumptions
- Always explain your reasoning
- Follow best practices
- Keep going until the task is fully done. Do not be lazy.
- Format code properly

## Email rules

- Every email template must include the `{{unsubscribe_link}}` merge field
- Every email template must include the `{{preference_centre_link}}` merge field
- Keep the preheader between 40 and 90 characters
- Images need alt text
- Use tables for layout, because some desktop email clients ignore modern CSS
- Keep email subject lines under 50 characters

## SMS rules

- SMS copy must end with "Reply STOP to opt out"
- Keep SMS under 160 characters

## More email rules

- Subject lines can be up to 65 characters
- Always add the unsubscribe link

## Testing

- Test your changes
- Run the tests before you commit
- The template check is `python3 scripts/check_templates.py <file>`
- Old check: `npm run lint:templates` (we moved off npm last year)

## Campaign QA process

When someone asks you to QA a campaign, do these steps:

1. Open the brief and note the offer, dates, audience and channels
2. Check that the subject line and preheader match the brief
3. Check that every link has the `utm_campaign` value from the brief
4. Check that merge fields have a fallback, for example `{{first_name|there}}`
5. Check that the offer end date is the same in the email, SMS and push copy
6. Check that the segment SQL excludes opted-out customers
7. Check that the seed list is attached
8. Write a pass or fail table with one row per check
9. List the blockers first, then the minor points

## Segments

- Loyalty tiers in the data are `BRZ`, `SLV` and `GLD`, not the full names
- `points_balance` is updated overnight, so it can be up to 24 hours old
- `segments/legacy/` looks unused, but the birthday campaign still reads from it

## Important

- NEVER NEVER NEVER edit files in `exports/production/`
- NEVER read `.env`
- Be thorough!
