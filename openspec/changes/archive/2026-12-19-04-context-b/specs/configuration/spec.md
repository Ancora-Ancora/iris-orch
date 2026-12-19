# Spec Delta

## ADDED Requirements

### Requirement: Settings of compaction
Compaction SHALL be configured like the other settings, with the same precedence: `IRIS_COMPACT_THRESHOLD`, a number from 0 to 1 (default 0.8), the share of the Context budget above which the Conversation is compacted, 1 meaning never; and `IRIS_KEEP_RECENT`, a whole number from 0 up (default 6), the recent messages left identical. An invalid value SHALL be a configuration error naming the setting.

#### Scenario: Default compaction
- **WHEN** neither setting is configured
- **THEN** the share is 0.8 and the recent messages are 6

#### Scenario: Compaction from the environment
- **GIVEN** `IRIS_COMPACT_THRESHOLD=1` in the environment and `IRIS_KEEP_RECENT=0` in `.env`
- **WHEN** the configuration is read
- **THEN** the share is 1 and the recent messages are 0

#### Scenario: Invalid compaction setting
- **WHEN** `IRIS_COMPACT_THRESHOLD` is `1.5`, `-0.1`, `0,8` or `nan`, or `IRIS_KEEP_RECENT` is `-1` or `due`
- **THEN** reading the configuration fails with an error naming that setting
