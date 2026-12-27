# Instructions for coding agents

What to keep to when changing this repository.

- **A confirmation stays on what it confirms.** Put `.confirmationDialog` directly on the button or
  row that asks, always: never on a page, a `List`, a `Section` or another container around it. The
  system draws the dialog as a popover that points at the view it is attached to, so on a container
  it appears in the wrong place. A component that draws the button itself takes the confirmation as a
  parameter, so its user does not have to put the dialog around the whole component.
- **One type per file**, named after it, and a `#Preview` for every view.
- **Every component is in the gallery** (`Gallery`), with its variants, and names the frontend element
  it is the counterpart of (`FrontendComponent`).
