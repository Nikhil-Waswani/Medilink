# MediLink

**Live app:** [https://mediiliink.netlify.app/](https://mediiliink.netlify.app/)

## a. What MediLink is

MediLink is a freelance medical consultation platform that connects patients with doctors and medical students for online consultations, built with Flutter and Firebase.

**The real-life problem it solves:** many people struggle to get quick, affordable medical advice — especially in rural areas, or when they can't visit a clinic in person. On top of that, some patients feel uncomfortable discussing sensitive health issues face-to-face. MediLink gives them a secure, private online platform to consult a doctor instead. At the same time, it opens up a freelancing opportunity for doctors and medical students, who currently have no simple way to offer paid consulting to patients outside of a traditional clinic — so the platform helps both sides at once.

**What makes it different:** a **Second Opinion System** lets a patient get input from more than one doctor on the same concern before committing to an appointment, and an **Anonymous Consultation Mode** lets a patient hide their identity when discussing something sensitive.

**Who it's for:**
- **Patients** who need fast or private medical advice.
- **Doctors and medical students** who want to offer freelance medical consultations.

## b. Live deployment

👉 **[https://mediiliink.netlify.app/](https://mediiliink.netlify.app/)**

## c. Features

**For patients:**
- Sign up / log in as a patient
- Post a health concern (title, category, description, symptoms, duration, current medications, urgency level)
- **Anonymous Consultation Mode** — post a concern without your name attached, for sensitive issues
- Browse responses from multiple doctors on the same concern (a **Second Opinion System**)
- Get a proposed appointment from a doctor and pay to confirm it
- Chat in real time with a doctor once an appointment is confirmed
- Dashboard with an overview of active concerns and past consultations

**For doctors:**
- Sign up / log in as a doctor, with specialization and license number
- Browse all patient-posted concerns
- Respond to a patient's concern with an initial opinion
- Schedule a proposed appointment (date & time) directly from a patient's post
- Dedicated **Appointments** screen showing pending (unpaid) and confirmed appointments
- Chat in real time with a patient once their appointment is paid/confirmed
- Dashboard with real counts of confirmed appointments, earnings, and recent activity
- Public-facing doctor profile with real stats (patients helped, consultations completed)

**Platform-wide:**
- Firebase Firestore as a real-time backend (no page refresh needed to see new responses/messages)
- Responsive layout across mobile, tablet, and desktop screen sizes

## d. AI tool used to build this project

This project was built with the help of **Claude (Anthropic)** as an AI pair-programmer throughout development. MediLink itself does not currently have an AI feature built into the app — Claude was used as a development tool, not as a runtime feature of MediLink.

**What Claude was used for:**
- Auditing and completing an existing, partially-built Flutter + Firebase codebase
- Writing the Firestore backend logic for doctor responses, appointment scheduling, payment confirmation, and real-time chat
- Fixing UI and state-management bugs (e.g. a shared text controller bug, a broken dark-theme causing white-on-white text, and a compile-breaking reference to a commented-out variable)
- Wiring dashboard screens to real Firestore data instead of hardcoded placeholder data
- General code review passes for consistency and correctness across the whole codebase

**Representative instructions given to Claude** (this is the "prompting" used, since there was no single fixed system prompt — development happened through an iterative conversation):

> "Start completing step by step."

> "Continue — add missing logic and Firebase connectivity where needed."

> "Recheck everything again — UI, logic."

Each instruction was followed by Claude reading the actual project source, identifying gaps between the UI and the backend, and implementing the missing logic end-to-end (Firestore reads/writes, navigation, state).

## e. Tools, services, and technologies used

| Category | Tool/Service |
|---|---|
| Frontend framework | Flutter (Dart) |
| Backend / database | Firebase Cloud Firestore |
| Hosting / deployment | Netlify |
| AI development assistant | Claude (Anthropic) |
| Version control | Git |

## f. Screenshots

> Add at least 3 screenshots of the app in action here before submitting. Create a `screenshots/` folder in the project root, drop your images in it, and reference them like this:

### Patient Dashboard
![Patient dashboard](screenshots/patient-dashboard.png)

### Posting a Concern
![Post a concern](screenshots/post-concern.png)

### Doctor Responding to a Patient
![Doctor response](screenshots/doctor-response.png)

### Payment Screen
![Payment](screenshots/payment.png)


Suggested screens to capture: the patient dashboard, the post-concern form, a doctor's response on a patient's post, the payment screen, and the chat screen.

## g. How to use MediLink

Go to the live app: **[https://mediiliink.netlify.app/](https://mediiliink.netlify.app/)**

To properly try out the platform, you'll need **two accounts** — one as a patient and one as a doctor — since the whole flow is two-sided.

**1. Create your two accounts**
- Sign up once as a **Patient**.
- Sign up again (different email) as a **Doctor**, filling in your specialization and license number.

**2. Sign in and use each side**

**As a Patient, you can:**
- Post a new health concern, with symptoms, urgency, duration, and current medications
- Optionally turn on **Anonymous Mode** so your name isn't shown to doctors
- Check back on your consultations to see doctor responses (you may get more than one opinion)
- Once a doctor proposes an appointment, pay to confirm it
- Chat with the doctor in real time once the appointment is confirmed

**As a Doctor, you can:**
- Browse all patient-posted concerns
- Respond to a concern with your initial opinion
- Schedule a proposed appointment (date & time) for a patient whose concern you responded to
- Check your **Appointments** screen to see which are still awaiting payment and which are confirmed
- Chat with the patient in real time once they've paid and the appointment is confirmed
- View your dashboard for a live count of confirmed appointments, earnings, and recent activity

The easiest way to see the full loop end-to-end: post a concern as the patient, switch to the doctor account and respond + schedule an appointment, switch back to the patient account and pay, then open the chat from either account.

