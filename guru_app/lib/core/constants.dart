import 'package:flutter/material.dart';

/// Guru brand primary.
const Color kGuruPrimary = Color(0xFF1769E0);

const String authBoxName = 'auth';
const String scheduleBoxName = 'schedule';
const String sessionsBoxName = 'sessions';

/// Public Agora App ID (from https://console.agora.io/).
const String kAgoraAppId = String.fromEnvironment(
  'AGORA_APP_ID',
  defaultValue: '9abba5a83a294a6a969be3540be421a7',
);

const String kAuthOnboardingComplete = 'onboarding_complete';
const String kAuthProfileComplete = 'profile_complete';
const String kAuthUser = 'user';
