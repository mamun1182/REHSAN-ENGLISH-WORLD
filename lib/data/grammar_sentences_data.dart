import '../models/book_item.dart';

class GrammarSentencesData {
  static List<BookItem> getGrammarItems() {
    return [
      BookItem(
        section: BookSection.grammar,
        category: 'Basics',
        title: '1. Alphabet, Vowels & Consonants',
        subtitle: 'অ্যালফাবেট, ভাওয়েল ও কনসোনেন্ট',
        meaning:
            'ইংরেজিতে মোট ২৬টি বর্ণ (Letter) আছে।\n• Vowel (স্বরবর্ণ) ৫টি: A, E, I, O, U\n• Consonant (ব্যঞ্জনবর্ণ) ২১টি: বাকি সব বর্ণ।',
        example: 'Apple (A হলো Vowel), Ball (B হলো Consonant)',
        emoji: '🔤',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Articles',
        title: '2. Use of A and An',
        subtitle: 'A এবং An-এর ব্যবহার (একটি বোঝাতে)',
        meaning:
            '• শব্দের শুরুতে Consonant থাকলে "A" বসে।\n• শব্দের শুরুতে Vowel (A, E, I, O, U) থাকলে "An" বসে।',
        example: 'A book, A cat, A boy | An apple, An egg, An umbrella',
        emoji: '🍎',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Articles',
        title: '3. Use of The',
        subtitle: 'The-এর ব্যবহার (নির্দিষ্ট কিছু বোঝাতে)',
        meaning:
            'কোনো নির্দিষ্ট ব্যক্তি, বস্তু বা পৃথিবীতে একটিই আছে এমন কিছুর আগে "The" বসে।',
        example: 'The sun (সূর্য), The moon (চাঁদ), The Padma, The Quran',
        emoji: '☀️',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Parts of Speech',
        title: '4. Noun (Naming Words)',
        subtitle: 'নাউন বা নাম পদ',
        meaning:
            'যেকোনো মানুষ, জায়গা, প্রাণী বা জিনিসের নামকে Noun বলে।',
        example: 'Rehsan (নাম), Dhaka (জায়গা), Tiger (প্রাণী), Book (জিনিস)',
        emoji: '🏷️',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Parts of Speech',
        title: '5. Pronoun (Substitute Words)',
        subtitle: 'প্রোনাউন বা নামের পরিবর্তে ব্যবহৃত শব্দ',
        meaning:
            'নামের বদলে যে শব্দ বসে তাকে Pronoun বলে। যেমন: I (আমি), We (আমরা), You (তুমি), He (সে-ছেলে), She (সে-মেয়ে), It (এটি), They (তারা)।',
        example: 'Rehsan is a good boy. He reads in class 2.',
        emoji: '👦',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Parts of Speech',
        title: '6. Verb (Action Words)',
        subtitle: 'ভার্ব বা কাজের শব্দ',
        meaning:
            'কোনো কাজ করা বোঝালে তাকে Verb বলে। যেমন: খাওয়া, যাওয়া, খেলা, পড়া।',
        example: 'Eat (খাওয়া), Play (খেলা), Read (পড়া), Sleep (ঘুমানো)',
        emoji: '🏃',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Parts of Speech',
        title: '7. Adjective (Describing Words)',
        subtitle: 'অ্যাডজেক্টিভ বা দোষ-গুণ-রং-সংখ্যা',
        meaning:
            'যে শব্দ কোনো নাম বা জিনিসের রং, আকার, সংখ্যা বা গুণ বোঝায় তাকে Adjective বলে।',
        example: 'A red rose (লাল গোলাপ), A good boy (ভালো ছেলে), Two pens',
        emoji: '🎨',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Number',
        title: '8. Singular & Plural (একবচন ও বহুবচন)',
        subtitle: 'একটি ও অনেকের হিসাব (s / es যোগ)',
        meaning:
            'একটি বোঝালে Singular আর একের বেশি বোঝালে Plural হয়। সাধারণত শব্দের শেষে s বা es যোগ করলে Plural হয়।',
        example: 'Book → Books, Cat → Cats, Box → Boxes, Mango → Mangoes',
        emoji: '🔢',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Pointing Words',
        title: '9. This / That / These / Those',
        subtitle: 'কাছের ও দূরের জিনিস চেনা',
        meaning:
            '• This = এইটি (কাছের ১টি)\n• That = ওইটি (দূরের ১টি)\n• These = এইগুলো (কাছের অনেক)\n• Those = ওইগুলো (দূরের অনেক)',
        example: 'This is my pen. That is a bird. These are apples.',
        emoji: '👉',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Helping Verbs',
        title: '10. Use of Am, Is, Are',
        subtitle: 'Am, Is, Are-এর সঠিক ব্যবহার',
        meaning:
            '• I-এর সাথে সবসময় "am" বসে।\n• He, She, It বা ১টি নামের সাথে "is" বসে।\n• We, You, They বা অনেকের সাথে "are" বসে।',
        example: 'I am Rehsan. He is happy. We are friends.',
        emoji: '✨',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Helping Verbs',
        title: '11. Use of Have & Has',
        subtitle: 'নিজের কাছে কিছু থাকা বোঝাতে',
        meaning:
            '• I, We, You, They এবং অনেকের সাথে "have" বসে।\n• He, She, It এবং ১টি নামের সাথে "has" বসে।',
        example: 'I have a bicycle. She has a cute doll.',
        emoji: '🎁',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Position Words',
        title: '12. Prepositions: In, On, Under',
        subtitle: 'কোন জিনিস কোথায় আছে বোঝাতে',
        meaning:
            '• In = ভিতরে\n• On = উপরে (লেগে থাকা)\n• Under = নিচে',
        example: 'The pen is in the bag. The book is on the table. The cat is under the chair.',
        emoji: '📦',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Sentence Rules',
        title: '13. Capital Letter & Full Stop (.)',
        subtitle: 'বড় হাতের অক্ষর ও দাঁড়ি ব্যবহারের নিয়ম',
        meaning:
            '• প্রতিটি ইংরেজি বাক্যের প্রথম অক্ষর Capital (বড় হাতের) হয়।\n• মানুষের নাম, দিন, মাসের প্রথম অক্ষর Capital হয়।\n• সাধারণ বাক্য শেষে Full Stop (.) বসে।',
        example: 'My name is Rehsan. Today is Sunday.',
        emoji: '✍️',
      ),
      BookItem(
        section: BookSection.grammar,
        category: 'Question Words',
        title: '14. Wh-Questions (প্রশ্ন তৈরি)',
        subtitle: 'What, Who, Where, When, How',
        meaning:
            '• What = কী\n• Who = কে\n• Where = কোথায়\n• When = কখন\n• How = কেমন / কীভাবে\nপ্রশ্নবোধক বাক্যের শেষে (?) চিহ্ন বসে।',
        example: 'What is your name? Where do you live?',
        emoji: '❓',
      ),
    ];
  }

  static List<BookItem> getSentenceItems() {
    const rows = <List<String>>[
      // Greetings & Polite Words
      ['Greetings', 'Good morning!', 'গুড মর্নিং!', 'শুভ সকাল!', '🌅'],
      ['Greetings', 'Good afternoon!', 'গুড আফটারনুন!', 'শুভ বিকেল!', '🌤️'],
      ['Greetings', 'Good evening!', 'গুড ইভনিং!', 'শুভ সন্ধ্যা!', '🌆'],
      ['Greetings', 'Good night, sweet dreams!', 'গুড নাইট, সুইট ড্রিমস!', 'শুভ রাত্রি, সুন্দর স্বপ্ন দেখো!', '🌙'],
      ['Greetings', 'How are you?', 'হাউ আর ইউ?', 'তুমি কেমন আছো?', '😊'],
      ['Greetings', 'I am fine, thank you!', 'আই অ্যাম ফাইন, থ্যাংক ইউ!', 'আমি ভালো আছি, ধন্যবাদ!', '👍'],
      ['Greetings', 'What is your name?', 'হোয়াট ইজ ইয়োর নেইম?', 'তোমার নাম কী?', '🏷️'],
      ['Greetings', 'My name is Rehsan.', 'মাই নেইম ইজ রেহসান।', 'আমার নাম রেহসান।', '👦'],
      ['Greetings', 'How old are you?', 'হাউ ওল্ড আর ইউ?', 'তোমার বয়স কত?', '🎂'],
      ['Greetings', 'I am seven years old.', 'আই অ্যাম সেভেন ইয়ার্স ওল্ড।', 'আমার বয়স সাত বছর।', '7️⃣'],
      ['Greetings', 'Nice to meet you!', 'নাইস টু মিট ইউ!', 'তোমার সাথে দেখা হয়ে ভালো লাগলো!', '🤝'],
      ['Manners', 'Please give me a glass of water.', 'প্লিজ গিভ মি আ গ্লাস অব ওয়াটার।', 'দয়া করে আমাকে এক গ্লাস পানি দাও।', '💧'],
      ['Manners', 'Thank you very much!', 'থ্যাংক ইউ ভেরি মাচ!', 'আপনাকে অনেক ধন্যবাদ!', '🙏'],
      ['Manners', 'You are welcome.', 'ইউ আর ওয়েলকাম।', 'তোমাকে স্বাগতম।', '🤗'],
      ['Manners', 'I am sorry.', 'আই অ্যাম সরি।', 'আমি দুঃখিত।', '😔'],
      ['Manners', 'Excuse me, please.', 'এক্সকিউজ মি, প্লিজ।', 'মাফ করবেন / শুনুন।', '🙋'],
      ['Manners', 'May I help you?', 'মে আই হেল্প ইউ?', 'আমি কি তোমাকে সাহায্য করতে পারি?', '🤲'],

      // At Home
      ['At Home', 'Wake up, it is morning.', 'ওয়েক আপ, ইট ইজ মর্নিং।', 'ঘুম থেকে ওঠো, সকাল হয়ে গেছে।', '⏰'],
      ['At Home', 'Brush your teeth properly.', 'ব্রাশ ইয়োর টিথ প্রপারলি।', 'ভালো করে দাঁত মাজো।', '🦷'],
      ['At Home', 'Wash your hands before eating.', 'ওয়াশ ইয়োর হ্যান্ডস বিফোর ইটিং।', 'খাওয়ার আগে হাত ধুয়ে নাও।', '🧼'],
      ['At Home', 'I am hungry, Mom.', 'আই অ্যাম হাংরি, মম।', 'মা, আমার ক্ষুধা লেগেছে।', '🍽️'],
      ['At Home', 'The food is very delicious!', 'দ্য ফুড ইজ ভেরি ডেলিশাস!', 'খাবারটি খুবই সুস্বাদু!', '😋'],
      ['At Home', 'I love my father and mother.', 'আই লাভ মাই ফাদার অ্যান্ড মাদার।', 'আমি আমার বাবা ও মাকে ভালোবাসি।', '❤️'],
      ['At Home', 'Close the door, please.', 'ক্লোজ দ্য ডোর, প্লিজ।', 'দয়া করে দরজাটা বন্ধ করো।', '🚪'],
      ['At Home', 'Turn on the light.', 'টার্ন অন দ্য লাইট।', 'লাইটটি জ্বালাও।', '💡'],
      ['At Home', 'Turn off the fan.', 'টার্ন অফ দ্য ফ্যান।', 'পাখাটি বন্ধ করো।', '🌀'],
      ['At Home', 'Keep your toys in the box.', 'কিপ ইয়োর টয়েজ ইন দ্য বক্স।', 'তোমার খেলনাগুলো বাক্সে রাখো।', '🧸'],
      ['At Home', 'It is time to sleep.', 'ইট ইজ টাইম টু স্লিপ।', 'এখন ঘুমানোর সময় হয়েছে।', '😴'],

      // At School & Study
      ['At School', 'May I come in, teacher?', 'মে আই কাম ইন, টিচার?', 'শিক্ষক, আমি কি ভেতরে আসতে পারি?', '🏫'],
      ['At School', 'May I go to drink water?', 'মে আই গো টু ড্রিংক ওয়াটার?', 'আমি কি পানি খেতে যেতে পারি?', '💧'],
      ['At School', 'Open your English book.', 'ওপেন ইয়োর ইংলিশ বুক।', 'তোমার ইংরেজি বই খোলো।', '📖'],
      ['At School', 'Listen to me carefully.', 'লিসেন টু মি কেয়ারফুলি।', 'মনোযোগ দিয়ে আমার কথা শোনো।', '👂'],
      ['At School', 'I have done my homework.', 'আই হ্যাভ ডান মাই হোমওয়ার্ক।', 'আমি আমার বাড়ির কাজ শেষ করেছি।', '✅'],
      ['At School', 'Please lend me a pencil.', 'প্লিজ লেন্ড মি আ পেন্সিল।', 'দয়া করে আমাকে একটি পেন্সিল ধার দাও।', '✏️'],
      ['At School', 'I do not understand this.', 'আই ডু নট আন্ডারস্ট্যান্ড দিস।', 'আমি এটি বুঝতে পারছি না।', '🤔'],
      ['At School', 'Please say it again.', 'প্লিজ সে ইট অ্যাগেইন।', 'দয়া করে এটি আবার বলুন।', '🔁'],
      ['At School', 'Write neatly in your notebook.', 'রাইট নিটলি ইন ইয়োর নোটবুক।', 'তোমার খাতায় পরিষ্কার করে লেখো।', '📓'],
      ['At School', 'I love reading storybooks.', 'আই লাভ রিডিং স্টোরিবুকস।', 'আমি গল্পের বই পড়তে ভালোবাসি।', '📚'],

      // Play, Feelings & Daily Talk
      ['Play & Fun', 'Let us play together!', 'লেট আস প্লে টুগেদার!', 'চলো একসাথে খেলি!', '⚽'],
      ['Play & Fun', 'Wait for me!', 'ওয়েট ফর মি!', 'আমার জন্য অপেক্ষা করো!', '🏃'],
      ['Play & Fun', 'Be careful while running.', 'বি কেয়ারফুল হোয়াইল রানিং।', 'দৌড়ানোর সময় সাবধান থেকো।', '⚠️'],
      ['Play & Fun', 'Hurray! We won the game!', 'হুররে! উই ওন দ্য গেম!', 'হুররে! আমরা খেলায় জিতেছি!', '🏆'],
      ['Play & Fun', 'Do not tell a lie.', 'ডু নট টেল আ লাই।', 'মিথ্যা কথা বলবে না।', '🚫'],
      ['Play & Fun', 'Always speak the truth.', 'অলওয়েজ স্পিক দ্য ট্রুথ।', 'সবসময় সত্য কথা বলবে।', '🌟'],
      ['Play & Fun', 'Look at the bright moon!', 'লুক অ্যাট দ্য ব্রাইট মুন!', 'উজ্জ্বল চাঁদের দিকে তাকাও!', '🌙'],
      ['Play & Fun', 'The sky is blue today.', 'দ্য স্কাই ইজ ব্লু টুডে।', 'আজ আকাশ নীল।', '🌤️'],
      ['Play & Fun', 'I feel very happy today!', 'আই ফিল ভেরি হ্যাপি টুডে!', 'আজ আমার খুব ভালো লাগছে!', '😄'],
      ['Play & Fun', 'Do not be afraid.', 'ডু নট বি অ্যাফ্রেইড।', 'ভয় পেয়ো না।', '🦁'],
      ['Play & Fun', 'Share your things with friends.', 'শেয়ার ইয়োর থিংস উইথ ফ্রেন্ডস।', 'বন্ধুদের সাথে জিনিস ভাগ করে নাও।', '🤝'],
      ['Play & Fun', 'See you tomorrow!', 'সি ইউ টুমরো!', 'আগামীকাল দেখা হবে!', '👋'],
    ];

    return rows.map((r) {
      return BookItem(
        section: BookSection.sentences,
        category: r[0],
        title: r[1],
        subtitle: 'উচ্চারণ: ${r[2]}',
        meaning: r[3],
        emoji: r[4],
      );
    }).toList();
  }
}
