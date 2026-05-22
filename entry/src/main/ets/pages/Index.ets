import { abilityAccessCtrl, common, PermissionRequestResult, Permissions } from '@kit.AbilityKit';
import { ArcList, ArcListAttribute, ArcListItem, ArcListItemAttribute, LengthMetrics } from '@kit.ArkUI';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN = 0x0000;
const TAG = 'PasteButtonDemo';
const READ_PASTEBOARD_PERMISSION: Permissions = 'ohos.permission.READ_PASTEBOARD';

class TestLogEntry {
  readonly id: number;
  readonly message: string;

  constructor(id: number, message: string) {
    this.id = id;
    this.message = message;
  }
}

@Entry
@Component
struct Index {
  @State private pastedText: string = '';
  @State private status: ResourceStr = $r('app.string.status_initial');
  @State private demoText: string = '';
  @State private securityEnabled: boolean = true;
  @State private copiedReady: boolean = false;
  @State private pastePassed: boolean = false;
  @State private disabledChecked: boolean = false;
  @State private permissionChecked: boolean = false;
  @State private testLogs: TestLogEntry[] = [];

  private readonly systemPasteboard: pasteboard.SystemPasteboard = pasteboard.getSystemPasteboard();
  private readonly atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
  private logSequence: number = 0;

  aboutToAppear(): void {
    this.demoText = 'Watch paste test';
    this.logTest('App opened');
    this.requestPasteboardPermission();
  }

  private logTest(message: string): void {
    hilog.info(DOMAIN, TAG, '%{public}s', message);
    this.testLogs = [new TestLogEntry(this.logSequence++, message), ...this.testLogs].slice(0, 6);
  }

  /**
   * Exercises the direct pasteboard permission path for comparison with
   * `PasteButton`'s temporary user-tap authorization.
   */
  private requestPasteboardPermission(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.logTest('Permission requested');
    this.atManager.requestPermissionsFromUser(context, [READ_PASTEBOARD_PERMISSION])
      .then((data: PermissionRequestResult) => {
        this.permissionChecked = true;
        const permissionGranted: boolean = data.authResults.length > 0 && data.authResults[0] === 0;
        this.status = permissionGranted ? $r('app.string.status_permission_granted') : $r('app.string.status_permission_denied');
        this.logTest(`Permission result: ${JSON.stringify(data.authResults)}`);
      })
      .catch((err: BusinessError) => {
        this.permissionChecked = true;
        this.status = $r('app.string.status_permission_failed');
        this.logTest(`Permission request failed: ${err.code}`);
      });
  }

  /**
   * Handles every `PasteButton` click in this sample.
   *
   * `PasteButton` grants a short-lived pasteboard read authorization only when
   * the callback result is `PasteButtonOnClickResult.SUCCESS`. The sample checks
   * that result first, then reads the primary plain text from the system
   * pasteboard and displays it in the result field.
   *
   * @param source Human-readable name of the PasteButton variant being tested.
   * @param result Authorization result returned by `PasteButton`.
   * @param error Optional API 18 error details when authorization fails.
   */
  private handlePasteClick(source: string, result: PasteButtonOnClickResult, error?: BusinessError<void>): void {
    if (result !== PasteButtonOnClickResult.SUCCESS) {
      this.status = $r('app.string.status_auth_failed');
      this.logTest(`${source}: authorization failed, result=${result}, code=${error?.code ?? -1}`);
      console.error(JSON.stringify(error));
      return;
    }

    this.logTest(`${source}: authorized`);
    this.systemPasteboard.getData((err: BusinessError, data: pasteboard.PasteData) => {
      if (err) {
        this.status = $r('app.string.status_read_failed');
        this.logTest(`${source}: pasteboard read failed, code=${err.code}`);
        console.error(JSON.stringify(err));
        return;
      }

      const text: string = data.getPrimaryText();
      this.pastedText = text.length > 0 ? text : '';
      this.pastePassed = text.length > 0;
      this.status = text.length > 0 ? $r('app.string.status_auth_success') : $r('app.string.status_no_primary_text');
      this.logTest(text.length > 0 ? `${source}: pasted primary text` : `${source}: pasteboard text empty`);
    });
  }

  /**
   * Writes the text from the editable setup field to the system pasteboard.
   *
   * This helper is not part of `PasteButton`; it only gives the sample an easy
   * way to prepare clipboard content on a watch. The secure read path still goes
   * through `PasteButton` and its temporary authorization callback.
   */
  private seedPasteboard(): void {
    if (this.demoText.length === 0) {
      this.status = $r('app.string.status_enter_demo_text');
      this.logTest('Copy blocked: empty input');
      return;
    }

    const data: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.demoText);
    this.systemPasteboard.setData(data, (err: BusinessError) => {
      if (err) {
        this.status = $r('app.string.status_write_failed');
        this.logTest(`Pasteboard write failed: ${err.code}`);
        console.error(JSON.stringify(err));
        return;
      }
      this.copiedReady = true;
      this.status = $r('app.string.status_demo_copied');
      this.logTest('Demo text copied');
    });
  }

  @Builder
  private PrimaryPasteButton(width: number = 142, height: number = 46) {
    PasteButton({
      icon: PasteIconStyle.LINES,
      text: PasteDescription.PASTE,
      buttonType: ButtonType.Capsule
    })
      .enabled(this.securityEnabled)
      .iconSize(18)
      .layoutDirection(SecurityComponentLayoutDirection.HORIZONTAL)
      .fontSize(15)
      .fontStyle(FontStyle.Normal)
      .fontWeight(FontWeight.Medium)
      .fontFamily($r('app.string.font_family_harmonyos_sans'))
      .fontColor($r('app.color.on_accent'))
      .iconColor($r('app.color.on_accent'))
      .backgroundColor(this.securityEnabled ? $r('app.color.primary_paste_background') : $r('app.color.disabled_background'))
      .borderStyle(BorderStyle.Solid)
      .borderWidth(1)
      .borderColor(this.securityEnabled ? $r('app.color.primary_paste_border') : $r('app.color.disabled_border'))
      .borderRadius(22)
      .padding({ left: 18, right: 18, top: 10, bottom: 10 })
      .textIconSpace(8)
      .width(width)
      .height(height)
      .onClick((_event: ClickEvent, result: PasteButtonOnClickResult, error?: BusinessError<void>) => {
        this.handlePasteClick('Primary', result, error);
      })
  }

  /**
   * Builds compact `PasteButton` variants that keep the security component fully visible.
   *
   * The buttons demonstrate icon-only, text-only, and horizontal icon/text
   * styles. Earlier experiments with vertical layout and absolute positioning
   * returned authorization failures on the emulator, so this gallery keeps only
   * variants that remain visible and reliably tappable on a watch face.
   */
  @Builder
  private AttributeGallery() {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        PasteButton({ icon: PasteIconStyle.LINES, buttonType: ButtonType.Circle })
          .iconSize(21)
          .iconColor($r('app.color.icon_only_foreground'))
          .backgroundColor($r('app.color.icon_only_background'))
          .borderColor($r('app.color.icon_only_border'))
          .borderWidth(1)
          .borderStyle(BorderStyle.Solid)
          .width(48)
          .height(48)
          .onClick((_event: ClickEvent, result: PasteButtonOnClickResult, error?: BusinessError<void>) => {
            this.handlePasteClick('Icon only', result, error);
          })

        PasteButton({ text: PasteDescription.PASTE, buttonType: ButtonType.Normal })
          .fontSize(14)
          .fontWeight(700)
          .fontColor($r('app.color.text_paste_foreground'))
          .backgroundColor($r('app.color.text_paste_background'))
          .borderRadius({
            topLeft: 10,
            topRight: 18,
            bottomRight: 10,
            bottomLeft: 18
          })
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .width(82)
          .height(44)
          .onClick((_event: ClickEvent, result: PasteButtonOnClickResult, error?: BusinessError<void>) => {
            this.handlePasteClick('Text only', result, error);
          })
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')

      Row() {
        PasteButton({
          icon: PasteIconStyle.LINES,
          text: PasteDescription.PASTE,
          buttonType: ButtonType.ROUNDED_RECTANGLE
        })
          .layoutDirection(SecurityComponentLayoutDirection.HORIZONTAL)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .iconSize(18)
          .textIconSpace(6)
          .fontColor($r('app.color.on_accent'))
          .iconColor($r('app.color.on_accent'))
          .backgroundColor($r('app.color.position_paste_background'))
          .borderStyle(BorderStyle.Solid)
          .borderWidth(1)
          .borderColor($r('app.color.primary_paste_border'))
          .borderRadius(18)
          .padding({ left: 14, right: 14, top: 8, bottom: 8 })
          .width(150)
          .height(42)
          .onClick((_event: ClickEvent, result: PasteButtonOnClickResult, error?: BusinessError<void>) => {
            this.handlePasteClick('Bordered', result, error);
          })
      }
      .justifyContent(FlexAlign.Center)
      .width('100%')

    }
    .width('100%')
  }

  @Builder
  private StatusChip(label: ResourceStr, passed: boolean) {
    Row({ space: 6 }) {
      Text(passed ? $r('app.string.test_passed_mark') : $r('app.string.test_pending_mark'))
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(passed ? $r('app.color.success_text') : $r('app.color.pending_text'))

      Text(label)
        .fontSize(11)
        .fontColor($r('app.color.text_body'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
    }
    .width('100%')
    .height(30)
    .padding({ left: 12, right: 12 })
    .backgroundColor(passed ? $r('app.color.success_background') : $r('app.color.pending_background'))
    .borderRadius(17)
  }

  @Builder
  private FlowPage() {
    ArcList({ initialIndex: 0 }) {
      ArcListItem() {
        Text($r('app.string.page_title'))
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }
      .width('100%')
      .height(48)
      .autoScale(false)

      ArcListItem() {
        TextInput({ text: this.demoText, placeholder: $r('app.string.demo_text_placeholder') })
          .width(188)
          .height(42)
          .fontSize(13)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor($r('app.color.field_background'))
          .borderRadius(20)
          .padding({ left: 14, right: 14 })
          .onChange((value: string) => {
            this.demoText = value;
            this.copiedReady = false;
            this.pastePassed = false;
          })
      }
      .width('100%')
      .height(48)
      .autoScale(false)

      ArcListItem() {
        Button($r('app.string.copy_demo_button'))
          .width(188)
          .height(38)
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .backgroundColor($r('app.color.command_button_background'))
          .fontColor($r('app.color.on_accent'))
          .borderRadius(19)
          .onClick(() => {
            this.seedPasteboard();
          })
      }
      .width('100%')
      .height(44)
      .autoScale(false)

      ArcListItem() {
        Row() {
          this.PrimaryPasteButton()
        }
        .justifyContent(FlexAlign.Center)
        .width('100%')
      }
      .width('100%')
      .height(52)
      .autoScale(false)

      ArcListItem() {
        TextInput({ text: this.pastedText, placeholder: $r('app.string.pasted_text_placeholder') })
          .width(188)
          .height(48)
          .fontSize(13)
          .fontColor($r('app.color.text_primary'))
          .backgroundColor($r('app.color.field_background'))
          .borderRadius(18)
          .padding({ left: 14, right: 14 })
          .onChange((value: string) => {
            this.pastedText = value;
          })
      }
      .width('100%')
      .height(54)
      .autoScale(false)

      ArcListItem() {
        Row() {
          Text($r('app.string.enabled_label'))
            .fontSize(13)
            .fontColor($r('app.color.text_body'))
            .layoutWeight(1)
          Toggle({ type: ToggleType.Switch, isOn: this.securityEnabled })
            .width(46)
            .height(28)
            .onChange((isOn: boolean) => {
              this.securityEnabled = isOn;
              if (!isOn) {
                this.disabledChecked = true;
              }
              this.status = isOn ? $r('app.string.status_controls_enabled') : $r('app.string.status_primary_disabled');
            })
        }
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)
        .width(188)
        .height(34)
      }
      .width('100%')
      .height(40)
      .autoScale(false)

      ArcListItem() {
        Text(this.status)
          .fontSize(12)
          .fontColor($r('app.color.text_muted'))
          .textAlign(TextAlign.Center)
          .width(188)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .height(44)
      .autoScale(false)
    }
    .space(LengthMetrics.vp(8))
    .scrollBar(BarState.Auto)
    .fadingEdge(true)
    .chainAnimation(true)
    .width('100%')
    .height('100%')
    .padding({ top: 12, bottom: 24 })
  }

  @Builder
  private StylePage() {
    Scroll() {
      Column({ space: 8 }) {
        Text($r('app.string.style_page_title'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 10 })

        Text(this.demoText.length > 0 ? this.demoText : $r('app.string.demo_text_placeholder'))
          .fontSize(11)
          .fontColor($r('app.color.text_body'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .height(26)
          .padding({ left: 10, right: 10 })
          .backgroundColor($r('app.color.panel_background'))
          .borderRadius(13)

        this.AttributeGallery()

        Text(this.pastedText.length > 0 ? this.pastedText : $r('app.string.pasted_text_placeholder'))
          .fontSize(11)
          .fontColor($r('app.color.text_body'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .height(26)
          .padding({ left: 10, right: 10 })
          .backgroundColor($r('app.color.panel_background'))
          .borderRadius(13)
      }
      .width('100%')
      .padding({ left: 34, right: 34, top: 8, bottom: 20 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  private TestPage() {
    Scroll() {
      Column({ space: 8 }) {
        Text($r('app.string.test_page_title'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 12 })

        this.StatusChip($r('app.string.test_permission_ready'), this.permissionChecked)
        this.StatusChip($r('app.string.test_copy_ready'), this.copiedReady)
        this.StatusChip($r('app.string.test_paste_ready'), this.pastePassed)
        this.StatusChip($r('app.string.test_disabled_ready'), this.disabledChecked)

        Text($r('app.string.test_condition_title'))
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .margin({ top: 8 })

        Text($r('app.string.test_condition_summary'))
          .fontSize(11)
          .lineHeight(15)
          .fontColor($r('app.color.text_muted'))
          .textAlign(TextAlign.Center)
          .width('100%')

        Button($r('app.string.reset_test_button'))
          .fontSize(12)
          .height(34)
          .width('100%')
          .backgroundColor($r('app.color.secondary_button_background'))
          .fontColor($r('app.color.text_primary'))
          .borderRadius(19)
          .onClick(() => {
            this.pastedText = '';
            this.copiedReady = false;
            this.pastePassed = false;
            this.disabledChecked = false;
            this.permissionChecked = false;
            this.securityEnabled = true;
            this.status = $r('app.string.status_initial');
          })
      }
      .width('100%')
      .padding({ left: 34, right: 34, top: 8, bottom: 20 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  private LogPage() {
    ArcList({ initialIndex: 0 }) {
      ArcListItem() {
        Text($r('app.string.log_page_title'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }
      .width('100%')
      .height(44)
      .autoScale(false)

      ArcListItem() {
        Button($r('app.string.request_permission_button'))
          .fontSize(12)
          .height(34)
          .width(188)
          .backgroundColor($r('app.color.command_button_background'))
          .fontColor($r('app.color.on_accent'))
          .borderRadius(17)
          .onClick(() => {
            this.requestPasteboardPermission();
          })
      }
      .width('100%')
      .height(40)
      .autoScale(false)

      ForEach(this.testLogs, (item: TestLogEntry) => {
        ArcListItem() {
          Text(item.message)
            .fontSize(10)
            .fontColor($r('app.color.text_body'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width(188)
            .height(24)
            .padding({ left: 10, right: 10 })
            .backgroundColor($r('app.color.panel_background'))
            .borderRadius(12)
        }
        .width('100%')
        .height(30)
        .autoScale(false)
      }, (item: TestLogEntry) => item.id.toString())
    }
    .space(LengthMetrics.vp(8))
    .scrollBar(BarState.Auto)
    .fadingEdge(true)
    .chainAnimation(true)
    .width('100%')
    .height('100%')
    .padding({ top: 12, bottom: 24 })
  }

  /**
   * Builds the watch UI that hosts the secure paste examples.
   *
   * The app is split into compact Swiper pages so it feels natural on a round
   * watch face: paste flow, style gallery, test status, and test log.
   */
  build() {
    Column() {
      Swiper() {
        this.FlowPage()
        this.StylePage()
        this.TestPage()
        this.LogPage()
      }
      .indicator(true)
      .loop(false)
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
  }
}