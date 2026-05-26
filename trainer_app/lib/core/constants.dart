import 'package:flutter/material.dart';

const Color kTrainerPrimary = Color(0xFFE50914);

const String authBoxName = 'auth';
const String scheduleBoxName = 'schedule';
const String roomBoxName = 'rooms';
const String chatBoxName = 'trainer_chat';

/// Public Agora App ID (from https://console.agora.io/).
const String kAgoraAppId = String.fromEnvironment(
  'AGORA_APP_ID',
  defaultValue: '9abba5a83a294a6a969be3540be421a7',
);

const String kAuthLoggedIn = 'logged_in';
const String kAuthUser = 'user';
