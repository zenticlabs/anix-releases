Last updated: January 1, 2027
AniX for AniList (AniX) is an unofficial app for AniList (anilist.co). It has no ads and no tracking for advertising, and its developer doesn't sell data. What you do on AniList goes straight between your phone and AniList; AniX has a server only for its own forum. This policy says what the app uses, where it goes and how to delete it.
## Your AniList account
You sign in on AniList's site; AniX never sees your password. AniList gives the app an access token, which is kept encrypted on your phone and only sent to AniList.
With it the app reads and changes your AniList data when you use it: profile, anime and manga lists, scores, notes, favorites, posts, comments, likes, follows, notifications and account settings. This goes straight between your phone and AniList, and AniList's own privacy policy applies to it.
You can also use AniX as a guest, without an account.
## AniX's forum
AniX has a small forum of its own for suggestions, questions and problems, apart from AniList's. Using it is optional. Until you write, vote, like, report or block someone there, reading it tells the server nothing about who you are. Neither does the app's check for new AniX announcements, made every few hours while phone notifications are on. From then on, AniX's server keeps:
- What you write, with the AniList name and picture you have at that moment.
- Your votes, likes and reports, and who you blocked.
- A random code that the app creates and keeps encrypted on your phone, so that only this phone opens what is yours. The server keeps only its fingerprint (a hash), which opens nothing.
The forum never gets access to your AniList account, nor your lists.
What is public can be seen by anyone who uses the app, after it is approved. What is private is read only by you and by AniX's developer. When something is waiting for an answer, the developer gets a message on Discord. For what is public or reported, it has the name, the title and the beginning of the text; for what is private, only the name of who wrote. These messages are deleted from Discord within 30 days.
The server runs on Cloudflare, a service that processes this data for the developer and may do it outside your country. Your IP address is used for a minute to stop floods of messages, and AniX doesn't keep it.
What you write stays in the forum until you or AniX deletes it.
## What stays on your phone
- Settings, recent searches and your AniList name and ID.
- Copies of AniList's latest answers and images, so the app opens quickly. Copies not used for 30 days are deleted.
- Whether you accepted the terms.
- The code that opens what you wrote in AniX's forum. It stays when you sign out, so it's still there when you come back.
- Lists you import from a file. The file is read on the phone, and its titles are added to your AniList account.
Android may include app data in your device's backup, if you have that turned on.
## Crash reports
When the app crashes or fails, it sends a technical report to Sentry, a service that processes it for the developer on servers in Germany. It has the error, the app and Android versions, the phone model and a random installation ID. It's used only to fix problems and is deleted after at most 90 days.
## Other services
- Images, including the pictures of who writes in AniX's forum, come from AniList's servers and, for trailers, from video sites. Pictures and videos in forum discussions and in posts of the feed come from the sites their authors chose, when they show on the screen or you play the video. Like any site, all of them see your IP address.
- Links you open (AniList, trailers, streaming sites) follow those sites' policies.
- The edition distributed on GitHub also checks GitHub for new versions and, if you ask it to import a MyAnimeList user, reads that user's public page from MyAnimeList and Jikan. The Google Play edition does neither: it asks the Play Store on your phone whether there is a new version.
## Permissions
- Notifications: new episodes, AniList activity, AniX's announcements and answers in its forum.
- Start after the phone restarts: to keep scheduled episode alerts.
- Internet: to talk to AniList, AniX's forum and the services above.
- Only in the GitHub edition: installing its own updates.
## Security
All communication uses an encrypted connection (HTTPS).
## Deleting your data
- Signing out deletes the access token, your name and ID, recent searches and saved AniList answers from the phone.
- Clearing the app's data in Android's settings, or uninstalling it, deletes everything else kept on the phone.
- What you wrote in AniX's forum is deleted in the app: Forum, AniX, "Yours", "Delete my forum data". Do it before uninstalling. It leaves the server at once, and Cloudflare's backup copies and the messages on Discord within 30 days. If you were banned from the forum, only that code's fingerprint stays, so that the ban holds.
- If you no longer have that phone or the app, zenticlabs.github.io/anix-releases/delete.html says how to ask.
- You can revoke the app's access in AniList's settings, under Apps. Your AniList account and what you posted are deleted on AniList.
## Children
AniX isn't directed to children under 13.
## Changes and contact
If this policy changes, the new version appears here with its date.
Questions and requests: github.com/zenticlabs/anix-releases/issues. Messages there are public, so don't include personal data. For something private, write to the contact e-mail on AniX's page on Google Play.
