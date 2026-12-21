enum GDForegroundStatus {
  checking(''),
  unsupported(''),
  stopped('gh_deck.foreground.stopped'),
  running('gh_deck.foreground.running'),
  unavailable('');

  const GDForegroundStatus(this.taskMessage);

  final String taskMessage;

  static GDForegroundStatus? fromTaskMessage(Object message) => switch (message) {
    'gh_deck.foreground.stopped' => stopped,
    'gh_deck.foreground.running' => running,
    _ => null,
  };
}
