## Frontend & UI (React / shadcn / Tailwind v4)

- **Component-first**: Always inspect `components/ui/` or `packages/ui` before writing UI. Compose existing **shadcn/ui** primitives instead of raw HTML wherever an equivalent exists (`<Button>` over `<button>`, `<Input>` over `<input>`, `<Card>` over a styled `<div>`). Plain `<div>` is fine for layout wrappers.
- **Semantic tokens only**: Use CSS variable classes (`bg-background`, `bg-card`, `bg-muted`, `bg-accent`, `text-foreground`, `text-muted-foreground`, `text-primary`, `text-destructive`, `border-border`, `border-input`, `bg-destructive/10`) and Tailwind spacing/radius scales (`p-4`, `rounded-xl`). Inline `style` is strictly off-limits.
- **Standard UI patterns**:
  - _Flush top-image card_: `<Card className="pt-0">` with the image wrapper `<div>` placed before `<CardHeader>`.
  - _Equal-height grid card_: `<Link className="h-full"><Card className="h-full">` with `<CardContent className="mt-auto">` to pin bottom content.
  - _Filter chip_: `<Button variant="default"|"secondary" size="sm" className="rounded-full">`.
  - _Dimmed overlay_: `absolute inset-0 bg-background/75 backdrop-blur-[2px]` inside the relative wrapper.
  - _Top-accent card_: Add `border-t-2 border-t-primary` on `<Card>`.
- **React state**: Use conditional rendering to reset state on unmount; use `<Activity>` to preserve state and DOM while hiding a subtree. Effects are cleaned up while hidden and re-run when visible, so keep subscriptions or timers that must survive hiding outside the subtree.
