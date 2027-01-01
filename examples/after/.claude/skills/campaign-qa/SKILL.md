---
name: campaign-qa
description: QA a campaign against its brief before launch. Use when asked to QA, check or sign off an email, SMS or push campaign.
---

# Campaign QA

1. Open the brief and note the offer, dates, audience and channels.
2. Check that the subject line and preheader match the brief.
3. Check that every link has the `utm_campaign` value from the brief.
4. Check that merge fields have a fallback, for example `{{first_name|there}}`.
5. Check that the offer end date is the same in the email, SMS and push copy.
6. Check that the segment SQL excludes opted-out customers.
7. Check that the seed list is attached.

Report a pass or fail table with one row per check. List blockers first, then minor points.
