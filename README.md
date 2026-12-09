> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).

# How To Keep Work Running When Minimized

This HarmonyOS PC sample demonstrates work that continues while the window is minimized, built with ArkTS, ArkUI, Background Tasks Kit and Notification Kit. A 30-second export runs with no background task, with a transient task (suspend delay) or with a continuous task, records the timing of every step and the ability state, publishes progress and completion notifications, and releases all background resources at the end.

# Preview

<div>
  <img src="screenshots/1.png" width="24%" />
  <img src="screenshots/2.png" width="24%" />
  <img src="screenshots/3.png" width="24%" />
  <img src="screenshots/4.png" width="24%" />
</div>

# Use Cases

- Run an export that writes a CSV file in the app sandbox in 60 timed steps
- Request a suspend delay and release it when the export ends
- Start and stop a continuous task with the dataTransfer mode
- Ask for notification permission and keep working when it is denied
- Publish a progress notification and a completion notification
- Detect whether the app was suspended from the gaps between steps

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS Stage Model
- **Tools**: DevEco Studio, Hvigor
- **Libraries**:
    - `@kit.ArkUI`
    - `@kit.AbilityKit`
    - `@kit.CoreFileKit`
    - `@kit.BackgroundTasksKit`
    - `@kit.NotificationKit`
    - `@kit.BasicServicesKit`
    - `@kit.PerformanceAnalysisKit`

## Required Permissions

- ohos.permission.KEEP_BACKGROUND_RUNNING

## Dependencies

- No third-party ohpm dependencies.

# Directory Structure

```
entry/
|   src/
|       main/
│   module.json5
│
├───ets
│   ├───common
│   │       Logger.ets
│   │
│   ├───entryability
│   │       EntryAbility.ets
│   │
│   ├───entrybackupability
│   │       EntryBackupAbility.ets
│   │
│   ├───model
│   │       RunMode.ets
│   │
│   ├───pages
│   │       Index.ets
│   │
│   └───services
│           BackgroundGuard.ets
│           ExportJob.ets
│           Notifier.ets

```

# Constraints and Restrictions

## Supported Device

- HUAWEI MateBook Pro S (HarmonyOS PC, 2in1)
- HarmonyOS PC (2in1) devices

# License

**How To Keep Work Running When Minimized** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
