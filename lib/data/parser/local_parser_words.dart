// Keyword lists for the local parser. Lowercase; one inner list per phrase.
// Non-English words are a first draft and need a native speaker's review
// (see docs/language_tests.md).

List<List<String>> _phrases(List<String> phrases) => [
  for (final p in phrases) p.split(' '),
];

final saleWords = _phrases([
  'sold', 'sell', 'sells', 'selling', 'sale', //
  'becha', 'bechi', 'beche', 'bechay', 'bech', 'bechin', 'farokht',
  'بیچا', 'بیچی', 'بیچے', 'بیچیں', 'فروخت',
  'बेचा', 'बेची', 'बेचे',
  'jual', 'menjual', 'terjual', 'laku',
  'nimeuza', 'niliuza', 'uza', 'kuuza',
  'vendí', 'vendi', 'vendido', 'vendeu', 'vendemos',
]);

final expenseWords = _phrases([
  'bought',
  'buy',
  'spent',
  'spend',
  'purchase',
  'purchased',
  'paid for',
  'kharida',
  'kharidi',
  'kharide',
  'khareeda',
  'khareedi',
  'kharcha',
  'kharch',
  'خریدا',
  'خریدی',
  'خریدے',
  'خرچ',
  'خرچہ',
  'खरीदा',
  'खर्च',
  'beli',
  'membeli',
  'belanja',
  'nimenunua',
  'nilinunua',
  'kununua',
  'compré',
  'compre',
  'gasté',
  'gaste',
  'comprei',
  'gastei',
]);

final creditWords = _phrases([
  'lent',
  'loan',
  'on credit',
  'gave credit',
  'credit to',
  'udhaar diya',
  'udhar diya',
  'udhaar di',
  'udhar di',
  'udhaar diye',
  'ادھار دیا',
  'ادھار دی',
  'ادھار دیے',
  'उधार दिया',
  'kasih hutang',
  'ngutang',
  'mkopo',
  'fiado',
]);

final paymentWords = _phrases([
  'paid back',
  'gave back',
  'returned',
  'repaid',
  'received from',
  'wapas',
  'wapis',
  'واپس',
  'وصول',
  'wasool',
  'vasool',
  'वापस',
  'bayar hutang',
  'melunasi',
  'amerudisha',
  'amelipa deni',
]);

/// "Ali owes 200", "200 baqi": the rest of a sale is on credit.
final oweWords = _phrases([
  'owes',
  'owe',
  'owing',
  'due',
  'remaining',
  'balance',
  'baqi',
  'baaki',
  'baki',
  'udhaar',
  'udhar',
  'باقی',
  'ادھار',
  'उधार',
  'hutang',
  'utang',
  'anadaiwa',
  'deni',
  'debe',
  'deve',
]);

/// "Ali paid 1300" inside a sale.
final paidWords = _phrases([
  'paid',
  'gave',
  'diye',
  'دیے',
  'dibayar',
  'bayar',
  'alilipa',
  'pagó',
]);

/// Price of one item: "500 each", "har ek 500", "500 ka ek".
final perUnitWords = _phrases([
  'each', 'per', 'apiece', 'a piece', //
  'har ek', 'ka ek', 'ki ek', 'fi', 'ہر', 'فی',
  'kila', 'masing', 'satunya', 'cada', 'por',
]);

/// Words that follow a customer's name: "Ali ne", "Ramesh ko", "Ali owes".
const markersAfterName = {
  'ne',
  'ko',
  'se',
  'نے',
  'کو',
  'سے',
  'owes',
  'owe',
  'paid',
  'gave',
  'hutang',
  'utang',
  'anadaiwa',
  'debe',
  'deve',
  'pagó',
};

/// Words before a name, used only when the name is capitalized:
/// "lent 300 to Ali".
const markersBeforeName = {'to', 'from', 'dari', 'kepada', 'kwa', 'para'};

/// Filler words skipped around item names.
const linkWords = {
  'ka', 'ki', 'ke', 'of', 'at', 'for', 'worth', 'the', 'a', 'an', 'some',
  'rupay', 'rupaye', 'rupees', 'rupee', 'rs', 'rp', 'rupiah', 'taka',
  'shilingi', 'shillings', 'naira', 'pesos', 'dollars', 'cedis',
  'روپے', 'روپیہ', 'کا', 'کی', 'کے', 'رو', //
  'yang', 'seharga', 'harga', 'za', 'ya', 'la', 'de', 'aaj', 'today',
};

/// Every token used in a keyword phrase.
final keywordTokens = {
  for (final list in [
    saleWords,
    expenseWords,
    creditWords,
    paymentWords,
    oweWords,
    paidWords,
    perUnitWords,
  ])
    for (final phrase in list) ...phrase,
};

/// Words that are never a customer name or an item.
final notNames = {
  ...keywordTokens,
  ...markersAfterName,
  ...markersBeforeName,
  'i',
  'we',
  'me',
  'he',
  'she',
  'they',
  'you',
  'it',
  'my',
  'today',
  'yesterday',
  'and',
  'then',
  'also',
  'customer',
  'aaj',
  'kal',
  'maine',
  'main',
  'mein',
  'hum',
  'humne',
  'usne',
  'aap',
  'aur',
  'phir',
  'bhi',
  'diya',
  'diye',
  'di',
  'liya',
  'liye',
  'kiya',
  'kiye',
  'hai',
  'tha',
  'thi',
  'hain',
  'gaya',
  'mila',
  'mile',
  'میں',
  'نے',
  'آج',
  'اور',
  'دیا',
  'دیے',
  'لیا',
  'ہے',
  'تھا',
  'saya',
  'hari',
  'ini',
  'leo',
  'nimeuza',
  'ok',
  'okay',
};
