import 'package:forkcast/domain/engine/dates.dart';

/// Real situations Fig can react to. None of them is about having eaten too
/// much or too little: Fig is never sad, sick or hungry.
enum FigSituation {
  morningEmpty,
  middayEmpty,
  eveningEmpty,
  firstMealToday,
  proteinDone,
  fiberDone,
  jarFilled,
  walkLive,
  walkDone,
  streakGoing,
  dayReady,
  dayClosed,
  restDay,
  weighedIn,
  lateNight,
  backAfterBreak,
  tapped,
}

class FigLine {
  const FigLine(this.id, this.text);
  final String id;
  final String text;
}

/// Picks one short sentence, and never the same one twice within a week.
abstract final class Companion {
  static const quietDays = 7;

  static const lines = <FigSituation, List<String>>{
    FigSituation.morningEmpty: [
      'Morning. The plate is all yours.',
      'Clean plate, fresh start.',
      'What’s first on the table today?',
      'I set the table. You bring breakfast.',
      'New day, new plate.',
      'Good morning. I saved you a seat.',
      'The kettle’s on. What are we having?',
      'Bright and early. Shall we begin?',
    ],
    FigSituation.middayEmpty: [
      'Anything from this morning to add?',
      'We can fill in breakfast now, it’s quick.',
      'Paste it, snap it or search. I’m not picky.',
      'Lunch counts even when it’s late.',
      'Halfway through the day. What was on the menu?',
      'One photo or one paste, and the plate sets itself.',
      'Tell me about lunch.',
      'I’m curious what you had.',
    ],
    FigSituation.eveningEmpty: [
      'Rough numbers beat no numbers. Try quick calories.',
      'We can still catch up on today.',
      'A quick guess at dinner is good enough.',
      'Busy day? Add what you remember.',
      'Start with dinner, it’s the easy one.',
      'The table’s still set.',
      'No rush. One meal is a good start.',
      'Rest days exist too, if today is one.',
    ],
    FigSituation.firstMealToday: [
      'That looks good on the plate.',
      'First one down.',
      'Nice start.',
      'The table’s coming together.',
      'I like where this is going.',
      'Good colors on that plate.',
      'And we’re off.',
      'Now it looks like a kitchen.',
    ],
    FigSituation.proteinDone: [
      'Protein’s done for today.',
      'Protein target, reached.',
      'That’s the protein sorted.',
      'Your muscles say thanks.',
      'Protein: ticked off.',
      'Strong plate today.',
      'Protein’s in. The rest is seasoning.',
      'Solid. Protein is covered.',
    ],
    FigSituation.fiberDone: [
      'Fiber’s covered. Not everyone gets there.',
      'All that fiber. I’m proud, as a fruit.',
      'Fiber target reached. Quietly impressive.',
      'Beans, greens, grains. It adds up.',
      'That’s the fiber done.',
      'Plants, well played.',
      'Fiber’s in. Very fig of you.',
    ],
    FigSituation.jarFilled: [
      'Another jar full.',
      'That jar’s ready for its lid.',
      'The shelf looks fuller today.',
      'One more jar covered.',
      'Nice, that one was low this week.',
      'The pantry’s filling up.',
      'I heard a lid click.',
    ],
    FigSituation.walkLive: [
      'It’s a good moment for that walk.',
      'Shoes on? I’ll watch the kitchen.',
      'Your walk window is open.',
      'A short loop, then back to the table.',
      'Fresh air is on the menu.',
      'The walk counts itself. Just go.',
      'Leaves like me love a breeze.',
    ],
    FigSituation.walkDone: [
      'Walk’s done. Health saw it too.',
      'Good loop.',
      'That walk counted.',
      'Steps in, coins in.',
      'Back already? Well walked.',
      'Legs: thanked.',
      'That’s the walk ticked off.',
    ],
    FigSituation.streakGoing: [
      'You keep showing up. I noticed.',
      'Another day on the row.',
      'This is turning into a habit.',
      'The row’s getting long.',
      'Steady hands in this kitchen.',
      'You and me, every day.',
      'Look at that run of days.',
    ],
    FigSituation.dayReady: [
      'All set? Let’s lift the lid.',
      'Kitchen’s closing. Ready to see today?',
      'The plate looks finished to me.',
      'Shall we close up?',
      'One tap and we’ll see how it went.',
      'Last call before I wipe the table.',
      'I’ve got the cloche ready.',
    ],
    FigSituation.dayClosed: [
      'Table’s cleared. See you tomorrow.',
      'Lights off in the kitchen.',
      'That’s a wrap. Sleep well.',
      'Dishes are done.',
      'Good day at the table.',
      'Same table tomorrow?',
      'Closed for today. Nice work.',
    ],
    FigSituation.restDay: [
      'Rest day. Nothing to prove.',
      'Feet up. Your streak is safe.',
      'Take it easy, I’ve got the kitchen.',
      'Today isn’t scored. Enjoy it.',
      'Slow day, soft socks.',
      'Resting is part of it.',
      'No scores, no hurry.',
    ],
    FigSituation.weighedIn: [
      'Noted. The trend does the talking.',
      'One dot on the line, that’s all it is.',
      'Got it. Back to the food.',
      'Thanks. Single days wobble.',
      'In the book.',
      'That helps the math.',
      'Dot added.',
    ],
    FigSituation.lateNight: [
      'Late one? This can count for yesterday.',
      'Midnight kitchen. My favorite.',
      'Still up? Me too.',
      'Quiet out there.',
      'A night snack still belongs somewhere.',
      'The kitchen never really closes.',
      'Shh. Everyone’s asleep.',
    ],
    FigSituation.backAfterBreak: [
      'You’re back. I kept your seat.',
      'Good to see you again.',
      'No catching up needed. Start here.',
      'Where were we? Right, food.',
      'The table’s just as you left it.',
      'Welcome back. One meal is plenty.',
      'Hello again.',
    ],
    FigSituation.tapped: [
      'Hi.',
      'That tickles.',
      'I’m a fig, not a button.',
      'Careful, I’m ripe.',
      'Yes, chef?',
      'My leaf!',
      'You rang?',
      'Technically I’m a flower inside out.',
      'Squishy, right?',
      'Hello to you too.',
    ],
  };

  static String idOf(FigSituation s, int i) => '${s.name}.$i';

  /// [recent] maps line ids to the day (yyyymmdd) they were last said.
  /// The line chosen for a situation stays put for the whole day; when every
  /// line was used in the last week Fig simply keeps quiet.
  static FigLine? pick(FigSituation s, {required Map<String, int> recent, required DateTime today, bool fresh = false}) {
    final all = [for (final (i, t) in lines[s]!.indexed) FigLine(idOf(s, i), t)];
    final key = dateKey(today);
    if (!fresh) {
      for (final l in all) {
        if (recent[l.id] == key) return l;
      }
    }
    final cutoff = dateKey(addDays(today, -quietDays));
    final free = [for (final l in all) if ((recent[l.id] ?? 0) <= cutoff) l];
    if (free.isEmpty) return null;
    // Spread by day so the order is not the same every week.
    return free[(daysBetween(DateTime(2026), today).abs() + s.index * 3) % free.length];
  }

  /// [recent] without entries that no longer matter.
  static Map<String, int> prune(Map<String, int> recent, DateTime today) {
    final cutoff = dateKey(addDays(today, -quietDays));
    return {for (final e in recent.entries) if (e.value > cutoff) e.key: e.value};
  }
}
