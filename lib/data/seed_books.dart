const seedCategories = <Map<String, String>>[
  {
    'id': 'cat-ai',
    'name': 'Intelligence Artificielle',
    'description': 'IA, apprentissage automatique, deep learning et NLP.',
  },
  {
    'id': 'cat-cs',
    'name': 'Computer Science',
    'description': 'Systemes, reseaux, bases de donnees et genie logiciel.',
  },
  {
    'id': 'cat-programming',
    'name': 'Programmation',
    'description': 'Langages, bonnes pratiques et developpement logiciel.',
  },
  {
    'id': 'cat-data',
    'name': 'Data Science',
    'description': 'Analyse de donnees, statistiques et data engineering.',
  },
  {
    'id': 'cat-security',
    'name': 'Cybersecurite',
    'description': 'Securite applicative, reseaux, crypto et forensic.',
  },
  {
    'id': 'cat-auto',
    'name': 'Automobile',
    'description': 'Technologie automobile, vehicules et diagnostic.',
  },
  {
    'id': 'cat-mechanics',
    'name': 'Mecanique Automobile',
    'description': 'Moteurs, transmissions, maintenance et reparation.',
  },
  {
    'id': 'cat-electronics',
    'name': 'Electronique Automobile',
    'description': 'Capteurs, calculateurs, bus embarques et controle.',
  },
  {
    'id': 'cat-robotics',
    'name': 'Robotique',
    'description': 'Robots mobiles, ROS, controle et planification.',
  },
  {
    'id': 'cat-math',
    'name': 'Mathematiques',
    'description': 'Analyse, algebre, probabilites et optimisation.',
  },
  {
    'id': 'cat-economy',
    'name': 'Economie',
    'description': 'Microeconomie, macroeconomie, finance et politiques.',
  },
  {
    'id': 'cat-management',
    'name': 'Management',
    'description': 'Leadership, strategie, marketing et gestion de projet.',
  },
  {
    'id': 'cat-law',
    'name': 'Droit',
    'description': 'Droit civil, commercial, constitutionnel et numerique.',
  },
  {
    'id': 'cat-literature',
    'name': 'Litterature',
    'description': 'Litterature, culture generale et expression.',
  },
  {
    'id': 'cat-science',
    'name': 'Sciences',
    'description': 'Sciences generales, physique, chimie et biologie.',
  },
];

final seedCategoryNames = seedCategories.map((item) => item['name']!).toList();

final seedBooks = _buildSeedBooks();

List<Map<String, dynamic>> _buildSeedBooks() {
  final specs = <_BookSeed>[
    ..._items('cat-ai', 'Intelligence Artificielle', [
      ('Artificial Intelligence: A Modern Approach', 'Stuart Russell'),
      ('Deep Learning', 'Ian Goodfellow'),
      ('Hands-On Machine Learning', 'Aurelien Geron'),
      ('Pattern Recognition and Machine Learning', 'Christopher Bishop'),
      ('Machine Learning Yearning', 'Andrew Ng'),
      ('Reinforcement Learning: An Introduction', 'Richard Sutton'),
      ('Natural Language Processing with Transformers', 'Lewis Tunstall'),
      ('Generative Deep Learning', 'David Foster'),
      ('AI for Medicine', 'Pranav Rajpurkar'),
      ('Computer Vision: Algorithms and Applications', 'Richard Szeliski'),
      ('Probabilistic Machine Learning', 'Kevin Murphy'),
      ('Speech and Language Processing', 'Daniel Jurafsky'),
      ('Neural Networks and Deep Learning', 'Michael Nielsen'),
      ('Interpretable Machine Learning', 'Christoph Molnar'),
      ('Responsible AI in Practice', 'Patrick Hall'),
      ('MLOps Engineering at Scale', 'Carl Osipov'),
      ('Bayesian Reasoning and Machine Learning', 'David Barber'),
      ('Trustworthy Machine Learning', 'Kush Varshney'),
    ]),
    ..._items('cat-cs', 'Computer Science', [
      ('Computer Systems: A Programmer’s Perspective', 'Randal Bryant'),
      ('Introduction to Algorithms', 'Thomas H. Cormen'),
      ('Operating System Concepts', 'Abraham Silberschatz'),
      ('Computer Networking: A Top-Down Approach', 'James Kurose'),
      ('Database System Concepts', 'Abraham Silberschatz'),
      ('Distributed Systems', 'Maarten van Steen'),
      ('Clean Architecture', 'Robert C. Martin'),
      ('Clean Code', 'Robert C. Martin'),
      ('Design Patterns', 'Erich Gamma'),
      ('Software Engineering', 'Ian Sommerville'),
      ('Modern Operating Systems', 'Andrew Tanenbaum'),
      ('Compilers: Principles, Techniques, and Tools', 'Alfred Aho'),
      ('Computer Organization and Design', 'David Patterson'),
      ('Structure and Interpretation of Computer Programs', 'Harold Abelson'),
      ('Designing Data-Intensive Applications', 'Martin Kleppmann'),
    ]),
    ..._items('cat-programming', 'Programmation', [
      ('Effective Dart', 'Dart Team'),
      ('Flutter in Action', 'Eric Windmill'),
      ('Dart Apprentice', 'Jonathan Sande'),
      ('Java: The Complete Reference', 'Herbert Schildt'),
      ('Python Crash Course', 'Eric Matthes'),
      ('Automate the Boring Stuff with Python', 'Al Sweigart'),
      ('Effective Java', 'Joshua Bloch'),
      ('JavaScript: The Good Parts', 'Douglas Crockford'),
      ('You Don’t Know JS', 'Kyle Simpson'),
      ('The Pragmatic Programmer', 'Andrew Hunt'),
    ]),
    ..._items('cat-data', 'Data Science', [
      ('Python for Data Analysis', 'Wes McKinney'),
      ('Data Science from Scratch', 'Joel Grus'),
      ('Practical Statistics for Data Scientists', 'Peter Bruce'),
      ('Storytelling with Data', 'Cole Nussbaumer Knaflic'),
      ('Fundamentals of Data Engineering', 'Joe Reis'),
      ('Spark: The Definitive Guide', 'Bill Chambers'),
      ('Data Mining Concepts and Techniques', 'Jiawei Han'),
      ('Introduction to Statistical Learning', 'Gareth James'),
    ]),
    ..._items('cat-security', 'Cybersecurite', [
      ('Web Application Security', 'Andrew Hoffman'),
      ('The Web Application Hacker’s Handbook', 'Dafydd Stuttard'),
      ('Practical Malware Analysis', 'Michael Sikorski'),
      ('Cryptography Engineering', 'Niels Ferguson'),
      ('Network Security Essentials', 'William Stallings'),
      ('Hacking: The Art of Exploitation', 'Jon Erickson'),
    ]),
    ..._items('cat-auto', 'Automobile', [
      (
        'Automotive Technology: Principles, Diagnosis, and Service',
        'James Halderman'
      ),
      ('Modern Automotive Technology', 'James Duffy'),
      ('Automotive Electrical and Engine Performance', 'James Halderman'),
      ('Automotive Engines: Diagnosis, Repair, Rebuilding', 'Tim Gilles'),
      ('Electric and Hybrid Vehicles', 'Tom Denton'),
      ('Automotive Mechatronics', 'Konrad Reif'),
      ('Vehicle Dynamics', 'Reza N. Jazar'),
      ('Bosch Automotive Handbook', 'Robert Bosch GmbH'),
      ('Automotive Sensors', 'John Turner'),
      ('Automotive Control Systems', 'Uwe Kiencke'),
      ('Diesel Engine Management', 'Konrad Reif'),
      ('Automotive Embedded Systems', 'Nicolas Navet'),
    ]),
    ..._items('cat-mechanics', 'Mecanique Automobile', [
      ('Automotive Mechanics', 'William Crouse'),
      ('Engine Testing Theory and Practice', 'Anthony Martyr'),
      ('Manual Transmissions and Transaxles', 'Chris Johanson'),
      ('Automotive Brake Systems', 'James Halderman'),
      ('Suspension and Steering Systems', 'Don Knowles'),
      ('Automotive Heating and Air Conditioning', 'Mark Schnubel'),
    ]),
    ..._items('cat-electronics', 'Electronique Automobile', [
      ('Automotive Electronics Handbook', 'Ronald Jurgen'),
      ('Controller Area Network Prototyping', 'Wilfried Voss'),
      ('Automotive Ethernet', 'Kirsten Matheus'),
      ('Embedded Automotive Systems', 'Nicolas Navet'),
      ('Vehicle Power Electronics', 'Ali Emadi'),
    ]),
    ..._items('cat-robotics', 'Robotique', [
      ('Introduction to Robotics', 'John Craig'),
      ('Robotics: Modelling, Planning and Control', 'Bruno Siciliano'),
      ('Probabilistic Robotics', 'Sebastian Thrun'),
      ('Robot Operating System', 'Anis Koubaa'),
      ('Autonomous Mobile Robots', 'Roland Siegwart'),
    ]),
    ..._items('cat-math', 'Mathematiques', [
      ('Linear Algebra and Its Applications', 'Gilbert Strang'),
      ('Calculus', 'James Stewart'),
      ('Probability and Statistics', 'Morris DeGroot'),
      ('Discrete Mathematics and Its Applications', 'Kenneth Rosen'),
      ('Convex Optimization', 'Stephen Boyd'),
    ]),
    ..._items('cat-economy', 'Economie', [
      ('Principles of Economics', 'N. Gregory Mankiw'),
      ('Microeconomic Theory', 'Andreu Mas-Colell'),
      ('Macroeconomics', 'Olivier Blanchard'),
    ]),
    ..._items('cat-management', 'Management', [
      ('Management', 'Stephen Robbins'),
      ('Competitive Strategy', 'Michael Porter'),
      ('Project Management Body of Knowledge', 'PMI'),
      ('Marketing Management', 'Philip Kotler'),
      ('The Lean Startup', 'Eric Ries'),
    ]),
    ..._items('cat-law', 'Droit', [
      ('Introduction au droit', 'Jean-Luc Aubert'),
      ('Droit des obligations', 'Philippe Malaurie'),
      ('Droit du numerique', 'Christiane Feral-Schuhl'),
    ]),
    ..._items('cat-literature', 'Litterature', [
      ('Le Petit Prince', 'Antoine de Saint-Exupery'),
      ('L’Etranger', 'Albert Camus'),
      ('Les Miserables', 'Victor Hugo'),
      ('La Boite a Merveilles', 'Ahmed Sefrioui'),
      ('Antigone', 'Jean Anouilh'),
    ]),
    ..._items('cat-science', 'Sciences', [
      ('University Physics', 'Hugh Young'),
      ('Chemistry: The Central Science', 'Theodore Brown'),
      ('Campbell Biology', 'Lisa Urry'),
      ('Astronomy Today', 'Eric Chaisson'),
      ('Environmental Science', 'G. Tyler Miller'),
    ]),
  ];

  return [
    for (var index = 0; index < specs.length; index++)
      _bookMap(index + 1, specs[index]),
  ];
}

List<_BookSeed> _items(
  String categoryId,
  String categoryName,
  List<(String, String)> values,
) {
  return [
    for (final value in values)
      _BookSeed(
        categoryId: categoryId,
        categoryName: categoryName,
        title: value.$1,
        author: value.$2,
      ),
  ];
}

Map<String, dynamic> _bookMap(int index, _BookSeed seed) {
  final code = 'BOOK-${index.toString().padLeft(3, '0')}';
  final totalCopies = 2 + (index % 5);
  final availableCopies = index % 9 == 0 ? 0 : 1 + (index % totalCopies);
  final createdAt = DateTime(2025, 1, 1).add(Duration(days: index));
  final updatedAt = createdAt.add(Duration(days: index % 12));
  return {
    'id': 'book_${index.toString().padLeft(3, '0')}',
    'code': code,
    'title': seed.title,
    'author': seed.author,
    'categoryId': seed.categoryId,
    'category': seed.categoryName,
    'categoryName': seed.categoryName,
    'description':
        'Ouvrage universitaire de reference pour approfondir ${seed.categoryName.toLowerCase()} avec des exemples et cas pratiques.',
    'language': index.isEven ? 'Francais' : 'Anglais',
    'pages': 180 + (index * 17) % 620,
    'publicationYear': 1995 + (index % 30),
    'status': availableCopies == 0 ? 'borrowed' : 'available',
    'totalCopies': totalCopies,
    'availableCopies': availableCopies,
    'likesCount': 3 + (index * 2) % 47,
    'dislikesCount': index % 4,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };
}

class _BookSeed {
  const _BookSeed({
    required this.categoryId,
    required this.categoryName,
    required this.title,
    required this.author,
  });

  final String categoryId;
  final String categoryName;
  final String title;
  final String author;
}
