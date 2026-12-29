# Card Game | EX1

משחק קלפים מול המחשב ל־iPhone במצב אופקי. המיקום שלכם קובע באיזה צד של השולחן תשחקו. בכל אחד מעשרת הסיבובים הקלף הגבוה מזכה בנקודה.

## סרטון הדגמה

https://github.com/user-attachments/assets/56dd8233-15e2-4aed-88ec-bd8543d266dd

[הסרטון המקורי באיכות מלאה (MP4, דקה ו־13 שניות)](Demo/EX1-Demo.mp4)

## צילומי מסך

<table dir="rtl">
  <tr>
    <td width="50%" align="center">
      <a href="Demo/Screenshots/menu.png"><img src="Demo/Screenshots/menu.png" alt="בתפריט מופיע השם Ehab וסיכה מסמנת את הצד המזרחי"></a><br>
      <strong>קביעת הצד לפי המיקום</strong>
    </td>
    <td width="50%" align="center">
      <a href="Demo/Screenshots/countdown.png"><img src="Demo/Screenshots/countdown.png" alt="שני קלפים הפוכים וחמש שניות עד לחשיפה הראשונה"></a><br>
      <strong>ספירה לאחור</strong>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="Demo/Screenshots/round.png"><img src="Demo/Screenshots/round.png" alt="בסיבוב העשירי נסיך יהלום גובר על שש יהלום והשחקן מקבל נקודה"></a><br>
      <strong>חשיפת הקלפים ועדכון הניקוד</strong>
    </td>
    <td width="50%" align="center">
      <a href="Demo/Screenshots/result.png"><img src="Demo/Screenshots/result.png" alt="מסך הסיום מציג את Ehab כמנצח עם שש נקודות וכפתור חזרה לתפריט"></a><br>
      <strong>תוצאת המשחק</strong>
    </td>
  </tr>
</table>

## הפעלה ב־Xcode

שלושת מסכי המשחק והמעברים ביניהם מוגדרים ב־[Main.storyboard](EX1/Base.lproj/Main.storyboard) באמצעות UIKit ו־Auto Layout.

1. פותחים את `EX1.xcodeproj`, בוחרים ב־Scheme בשם `EX1` ובסימולטור iPhone עם iOS 16 ומעלה ומריצים את הפרויקט.
2. בתפריט `Debug → Simulate Location` בוחרים ב־`West` או ב־`East` ומאשרים גישה למיקום בזמן השימוש. אם בקשת המיקום הסתיימה לפני בחירת המיקום, לוחצים על `TRY AGAIN`.
3. בפתיחה הראשונה לוחצים על `Insert name`, מזינים שם ושומרים. השם נשמר מקומית ב־`UserDefaults`. הסיכה על הגלובוס מסמנת את צד השחקן.
4. לוחצים על `START`. המשחק מתנהל אוטומטית. בסיום חוזרים לתפריט עם `BACK TO MENU`.

## קביעת הצד

הספרייה המקומית [LocationManager](LocationManager/Sources/LocationManager/LocationManager.swift) מטפלת בהרשאות ומבקשת דגימה אחת באמצעות `requestLocation()`. היא עוצרת את הבקשות ומחזירה דרך הפרוטוקול `LocationManagerDelegate` את קו האורך או שגיאה. האפליקציה שומרת רק את הצד בזיכרון. כדי לבדוק צד אחר, משנים את המיקום המדומה ומחזירים את האפליקציה מהרקע.

| קובץ לסימולציה | קו אורך | צד השחקן |
| --- | --- | --- |
| [West.gpx](Locations/West.gpx) | 34.7818 | מערב, שמאל |
| [East.gpx](Locations/East.gpx) | 34.8878 | מזרח, ימין |

קו אורך גדול מ־`34.817549168324334` משייך את השחקן למזרח. על הקו עצמו השחקן משויך למערב.

## מהלך המשחק

[CardGame.swift](EX1/Model/CardGame.swift) מנהל עשרה סיבובים מחפיסה מעורבבת של 52 קלפים. החשיפה הראשונה מתרחשת אחרי חמש שניות. הקלפים גלויים במשך שלוש שניות ומוסתרים לשתי שניות עד החשיפה הבאה.

אס הוא הקלף החזק ביותר. הקלף הגבוה מזכה בנקודה אחת. ערכים שווים משאירים את הניקוד ללא שינוי. במקרה של תיקו בתוצאה הסופית המחשב מנצח.

## בדיקות

הקיצור `⌘U` מריץ את בדיקות היחידה ואת בדיקות הממשק ב־Xcode. לבדיקות הממשק יש לבחור בסימולטור עם iOS 17 ומעלה ושפת מערכת אנגלית, כדי שהבדיקות יזהו את כפתורי הרשאת המיקום. בדיקת המשחק המלא אורכת קצת יותר מדקה.
