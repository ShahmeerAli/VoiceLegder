# Language test matrix

For each language: 10 spoken sentences, the expected entry, and what happened
on at least two real phones. A native speaker must check the sentences and the
keyword lists in `lib/data/parser/local_parser_words.dart` before launch.

Parser column: **local** = the on-phone rule parser (now), **online** = the
proxy parser (week 3). "check" means the app highlighted a field for the owner
to confirm. That is the correct behaviour when the sentence is ambiguous.

## Sentences from CLAUDE.md (automated in `test/parser_test.dart`)

| Language | Spoken | Expected | Local parser |
|---|---|---|---|
| English | Sold three shirts at five hundred each, Ali owes two hundred | sale 1500, paid 1300, Ali, qty 3 | ✅ |
| Urdu (Latin) | Ali ne 500 rupay wapas diye | payment_received 500, Ali | ✅ |
| Urdu (Latin) | aaj 2000 ka maal kharida | expense 2000, item "maal" | ✅ |
| Urdu (Latin) | Ramesh ko 300 udhaar diya | credit_given 300, Ramesh | ✅ |
| Indonesian | Jual 2 kaos 150 ribu, Budi hutang 50 ribu | sale 300000, paid 250000, Budi | ⚠️ amount 150000 marked "check" (total or each?) |
| Swahili | Nimeuza viatu viwili elfu tano kila kimoja | sale 10000, qty 2 | ✅ |

## Phone results

| Language | Sentence # | Phone 1 (model, Android) | Phone 2 (model, Android) | Notes |
|---|---|---|---|---|
| English | | | | |
| Urdu | | | | |
| Indonesian | | | | |

Things to record per phone: which speech language it offered (Settings >
Speech language), whether it needed internet to listen, and what text the
recognizer produced (digits or words, Urdu script or Latin).
