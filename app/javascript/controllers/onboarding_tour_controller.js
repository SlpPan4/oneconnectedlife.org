import { Controller } from "@hotwired/stimulus"
import { driver } from "driver.js"

export default class extends Controller {
  static values = { phase: String, page: String }

  connect() {
    if (!this.phaseValue) return
    // Small delay to let the page render
    requestAnimationFrame(() => this.startTour())
  }

  pageValueChanged() {
    // Turbo morph updated the page value — restart tour for the new context
    if (!this.phaseValue || !this.isConnected) return
    if (this.driverInstance) {
      this.driverInstance.destroy()
      this.driverInstance = null
    }
    requestAnimationFrame(() => this.startTour())
  }

  startTour() {
    const steps = this.stepsForCurrentContext()
    if (!steps || steps.length === 0) return

    this.driverInstance = driver({
      showProgress: false,
      allowClose: true,
      overlayOpacity: 0.5,
      stagePadding: 8,
      stageRadius: 8,
      popoverClass: "onboarding-popover",
      overlayColor: "#1e3a5f",
      steps: steps,
      onDestroyed: () => {
        if (this.phaseValue === "complete") {
          fetch("/onboarding/complete", {
            method: "PATCH",
            headers: {
              "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content,
              "Accept": "application/json"
            }
          })
        }
      }
    })

    this.driverInstance.drive()
  }

  get tourKey() {
    return `${this.phaseValue}:${this.pageValue}`
  }

  stepsForCurrentContext() {
    const tours = {
      // Phase 1: Create first promise
      "create_promise:promises_new": [
        {
          element: "[data-controller='promise-type']",
          popover: {
            title: "A promise to someone else",
            description: "Someone asked you for something. They're the customer — they accept the terms and decide if you kept your word.",
            side: "bottom", align: "start"
          },
          onHighlightStarted: () => {
            const radio = document.getElementById("promise_promise_type_other")
            if (radio) { radio.checked = true; radio.dispatchEvent(new Event("change", { bubbles: true })) }
          }
        },
        {
          element: "[data-controller='promise-type']",
          popover: {
            title: "A promise to yourself",
            description: "Same role, different motivation. You pick an accountability partner as your customer — someone who holds you to it and gives you honest feedback.",
            side: "bottom", align: "start"
          },
          onHighlightStarted: () => {
            const radio = document.getElementById("promise_promise_type_self")
            if (radio) { radio.checked = true; radio.dispatchEvent(new Event("change", { bubbles: true })) }
          }
        },
        {
          element: "#field-customer",
          popover: {
            title: "Every promise needs a customer",
            description: "You can't have a formal promise without someone to hold you accountable. Pick the person who'll decide whether you kept your word.",
            side: "bottom", align: "start"
          },
          onHighlightStarted: () => {
            const select = document.getElementById("promise_customer_id")
            if (select) {
              const fernando = Array.from(select.options).find(o => o.text.includes("Practice"))
              if (fernando) select.value = fernando.value
            }
          }
        },
        {
          element: "#field-title",
          popover: {
            title: "What are you promising?",
            description: "A short summary of the commitment.",
            side: "bottom", align: "start"
          },
          onDeselected: () => {
            const el = document.getElementById("promise_title")
            if (el && !el.value) el.value = "Go to the gym once in the next 48 hours"
          }
        },
        {
          element: "#field-conditions",
          popover: {
            title: "Conditions of satisfaction",
            description: "Clear, observable conditions. Maybe \"showed up at the gym for 10 minutes\" or \"completed a full workout and logged it.\" It's up to you and your customer — this is where you write down what you agreed.",
            side: "bottom", align: "start"
          },
          onDeselected: () => {
            const el = document.getElementById("promise_conditions_of_satisfaction")
            if (el && !el.value) el.value = "Did a 30-minute circuit and some foot balancing"
          }
        },
        {
          element: "#field-so-that",
          popover: {
            title: "The bigger picture",
            description: "What's the purpose behind this promise? Knowing the \"why\" helps both of you make better decisions if things need to change.",
            side: "bottom", align: "start"
          },
          onDeselected: () => {
            const el = document.getElementById("promise_so_that")
            if (el && !el.value) el.value = "I build a consistent exercise habit"
          }
        },
        {
          element: "[data-controller='deadline-picker']",
          popover: {
            title: "Due date",
            description: "A clear deadline you both agree on. If things change, you can renegotiate — but only before it passes.",
            side: "top", align: "start"
          },
          onDeselected: () => {
            const input = document.querySelector("[data-deadline-picker-target='input']")
            if (input && !input.value) {
              const btn = document.querySelector("[data-deadline-picker-hours-param='48']")
              if (btn) btn.click()
            }
          }
        }
      ],

      // Phase 1: After acceptance, fulfill it
      "create_promise:promises_show": [
        {
          element: "#promise-status",
          popover: {
            title: "Your promise is in progress!",
            description: "The ball is in your court now — it's up to you to deliver on what you promised.",
            side: "bottom", align: "start"
          }
        },
        {
          element: "#fulfill-btn",
          popover: {
            title: "Mark it fulfilled",
            description: "When you've done what you promised, click here. Your customer will then confirm whether they're satisfied.",
            side: "bottom", align: "start"
          }
        }
      ],

      // Phase 2a: Report status on the TPS promise
      "report:promises_show": [
        {
          element: "#report-section",
          popover: {
            title: "Send a status update",
            description: "When doubt creeps in, let your customer know early. This isn't a renegotiation — just a heads up. Try it: tell Fernando you're worried about the deadline.",
            side: "bottom", align: "start"
          }
        }
      ],

      // Phase 2b: Renegotiate the TPS promise (after Fernando acknowledges the report)
      "renegotiate:promises_show": [
        {
          popover: {
            title: "Fernando acknowledged your update",
            description: "He knows where things stand. Now that you've flagged the issue, let's formally renegotiate the terms."
          }
        },
        ...(document.getElementById("renegotiate-btn") ? [{
          element: "#renegotiate-btn",
          popover: {
            title: "Request renegotiation",
            description: "Click here to propose new terms. Change both the conditions and the deadline — your customer has to agree.",
            side: "bottom", align: "start"
          }
        }] : [])
      ],

      // Phase 3: After renegotiation confirmed, see the diff and fulfill
      "fulfill_tps:promises_show": [
        ...(document.getElementById("renegotiation-diff") ? [{
          element: "#renegotiation-diff",
          popover: {
            title: "Renegotiation confirmed!",
            description: "Fernando agreed to the new terms. You can see exactly what changed — the old values crossed out, the new ones applied.",
            side: "bottom", align: "start"
          }
        }] : [{
          popover: {
            title: "Renegotiation confirmed!",
            description: "Fernando agreed to the new terms."
          }
        }]),
        {
          element: "#fulfill-btn",
          popover: {
            title: "Now fulfill it",
            description: "With the new terms in place, go ahead and mark it done.",
            side: "bottom", align: "start"
          }
        }
      ],

    }

    if (this.tourKey === "create_promise:dashboard_show") {
      return this.dashboardAfterCreateSteps()
    }

    if (this.tourKey === "report:dashboard_show") {
      return this.dashboardAfterFulfillSteps()
    }

    if (this.tourKey === "complete:dashboard_show") {
      return this.scorecardSteps()
    }

    return tours[this.tourKey]
  }

  scorecardSteps() {
    return [
      {
        popover: {
          title: "Welcome to your dashboard",
          description: "We created a few extra promises to show you how the dashboard works — a mix of kept, renegotiated, and lapsed ones."
        }
      },
      {
        element: "#metrics-section",
        popover: {
          title: "Satisfaction rate: 80%",
          description: "4 out of 5 promises were kept. This is the big number — it measures how often people counting on you are taken care of.",
          side: "bottom", align: "start"
        }
      },
      {
        element: "#metrics-section",
        popover: {
          title: "Recovery rate: 66.7%",
          description: "When things went sideways, you renegotiated 2 out of 3 times instead of letting the promise lapse. Higher is better — it means you're communicating, not disappearing.",
          side: "bottom", align: "start"
        }
      },
      {
        element: "#metrics-section",
        popover: {
          title: "The goal",
          description: "Keep both numbers high. When you can't keep a promise, renegotiate early — don't let it slip. That's the difference between a broken promise and a managed one.",
          side: "bottom", align: "start"
        }
      },
      {
        popover: {
          title: "Practice vs Real",
          description: "Everything you just did is in Practice mode — promises with Fernando, your practice partner. When you're ready, invite a real person and switch to Real mode. The two are completely separate: different promises, different metrics."
        }
      },
      {
        popover: {
          title: "You're all set!",
          description: "Keep practicing with Fernando anytime, or invite someone and make a real promise. You can switch between Practice and Real using the toggle at the top."
        }
      }
    ]
  }

  dashboardAfterFulfillSteps() {
    const promiseCards = document.querySelectorAll("[data-promise-filter-target='promise']")
    const tpsCard = Array.from(promiseCards).find(card =>
      card.querySelector(".bg-green-100") // in_progress badge — the TPS promise
    )

    const steps = [{
      popover: {
        title: "First promise complete!",
        description: "Fernando confirmed he's satisfied. We also created a second practice promise for you — \"Finish the TPS report.\" Fernando already accepted it."
      }
    }]

    if (tpsCard) {
      steps.push({
        element: tpsCard,
        popover: {
          title: "Click to continue",
          description: "Trust comes from communicating, not just delivering. Let's practice reporting your status and renegotiating.",
          side: "bottom", align: "start"
        }
      })
    }

    return steps
  }

  dashboardAfterCreateSteps() {
    // Check if there's already an accepted (in_progress) promise — means Fernando already accepted
    const promiseCards = document.querySelectorAll(".space-y-2 a[href^='/promises/']")
    const hasAcceptedPromise = Array.from(promiseCards).some(card =>
      card.querySelector(".bg-green-100") // in_progress badge
    )

    if (hasAcceptedPromise) {
      // Fernando already accepted — point user to the promise
      const firstPromise = promiseCards[0]
      return [{
        element: firstPromise,
        popover: {
          title: "Fernando accepted!",
          description: "Click your promise to see it and mark it fulfilled.",
          side: "bottom", align: "start"
        }
      }]
    }

    // Still pending — show countdown
    return [{
      popover: {
        title: "Waiting for your customer...",
        description: this.countdownDescription(15),
        side: "bottom", align: "start"
      },
      onHighlighted: () => {
        this.startCountdown(15)
      }
    }]
  }

  countdownDescription(seconds) {
    return `You just made a promise. Now it needs to be accepted by your customer before it's in progress.<br><br>Fernando will accept in <strong id="countdown-seconds">${seconds}</strong> seconds. In practice, you might record a promise while talking to your customer — they accept it right here, live.`
  }

  startCountdown(seconds) {
    let remaining = seconds
    this.countdownInterval = setInterval(() => {
      remaining--
      const el = document.getElementById("countdown-seconds")
      if (el) el.textContent = remaining
      if (remaining <= 0) {
        clearInterval(this.countdownInterval)
      }
    }, 1000)
  }

  disconnect() {
    if (this.countdownInterval) {
      clearInterval(this.countdownInterval)
    }
    if (this.driverInstance) {
      this.driverInstance.destroy()
    }
  }
}
