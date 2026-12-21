import {
  ChangeDetectionStrategy,
  Component,
  ElementRef,
  afterNextRender,
  effect,
  input,
  signal,
  untracked,
  viewChild,
} from "@angular/core"
import createLoop from "raf-loop"
import createConfig from "../../lib/create-config"
import createRenderer from "../../lib/create-renderer"

// Fast screens paint at the same speed as a 60 Hz one.
const STEP_MS = 1000 / 60

@Component({
  selector: "app-art",
  template: "<canvas #canvas></canvas>",
  // cover keeps the art filling the window after a resize or rotation.
  styles: `
    :host {
      position: absolute;
      inset: 0;
    }
    canvas {
      display: block;
      width: 100%;
      height: 100%;
      object-fit: cover;
    }
  `,
  changeDetection: ChangeDetectionStrategy.OnPush,
})
export class ArtComponent {
  readonly map = input.required<string>()
  readonly palette = input.required<string[]>()
  readonly seed = input<string | undefined>(undefined)

  private readonly canvasRef = viewChild.required<ElementRef<HTMLCanvasElement>>("canvas")
  private readonly ready = signal(false)

  // eslint-disable-next-line @typescript-eslint/no-explicit-any
  private loop: any

  constructor() {
    afterNextRender(() => this.ready.set(true))

    effect(() => {
      this.map()
      this.palette()
      this.seed()
      if (this.ready()) {
        untracked(() => this.draw())
      }
    })
  }

  draw(): void {
    const config = createConfig({
      maps: [this.map()],
      palettes: [this.palette()],
      seed: this.seed(),
      height: window.innerHeight,
      width: window.innerWidth,
    })

    this.refresh(config)
  }

  stop(): void {
    if (this.loop) this.loop.stop()
  }

  private refresh(config: ReturnType<typeof createConfig>): void {
    if (this.loop) this.loop.stop()

    this.loop = createLoop()

    const canvas = this.canvasRef().nativeElement
    const context = canvas.getContext("2d", {
      willReadFrequently: true,
    }) as CanvasRenderingContext2D
    const background = new Image()

    const pixelRatio = typeof config.pixelRatio === "number" ? config.pixelRatio : 1
    canvas.width = config.width * pixelRatio
    canvas.height = config.height * pixelRatio

    background.onload = () => {
      const renderer = createRenderer({
        ...config,
        context,
        backgroundImage: background,
      })

      renderer.clear()
      let elapsed = STEP_MS
      this.loop.on("tick", (dt: number) => {
        elapsed = Math.min(elapsed + dt, 2 * STEP_MS)
        if (elapsed < STEP_MS) return
        elapsed -= STEP_MS
        renderer.step()
      })
      this.loop.start()
    }

    background.src = config.backgroundSrc
  }
}
