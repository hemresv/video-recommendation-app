# Video Reels Recommendation Engine

How can a short-video feed reflect a viewer’s interests while still introducing new topics? For our COM2058 Database Management project, we built a recommendation engine with Python, Flask and MySQL. It combines viewing history with the preferences of a similar viewer.

[View the project presentation (PDF)](./presentation.pdf)

## How the feed works

The **AABC** pattern reserves three of every four slots for familiar topics and one for discovery. If gaming ranks first and finance ranks second, a feed might look like this.

| Slot | Selection rule | Example |
| --- | --- | --- |
| A | Highest-ranked category | Gaming |
| A | Another video from the same category | Gaming |
| B | Second-ranked category | Finance |
| C | A randomly selected category with no prior interaction | Astronomy |

### Scoring interactions

The engine uses the fraction of a video watched to estimate interest, even when the viewer never presses a button.

| Interaction | Score |
| --- | --- |
| Watch | Based on the percentage watched |
| Like | Watch score + 20 points |
| Share | 100 points |
| Dislike | 0 points |

### Including a similar viewer’s preferences

The engine looks up the most similar viewer in `USER_SIMILARITY`. It adds 10% of that viewer’s category score to the active viewer’s score. For example, a personal score of 60 and a similar viewer’s score of 80 give a combined score of **68**.

## Database and application

- `VIDEO_CATEGORY` links videos to categories, allowing one video to belong to several topics.
- `USER_INTERACTION` records viewing time and actions such as likes, skips and shares.
- `USER_CATEGORY_PREFERENCE` stores category scores for each viewer.
- Flask serves the feed as JSON. The backend uses `mysql-connector-python` to query MySQL and update interaction records.

## Explore the project

Start with [the database setup](./database_setup.sql) to see how the data is organized. Then follow the feed logic in [the Flask backend](./app.py) and inspect [the web interface](./index.html).

## Contributors

Eren Güner · Ada Özarslan · Halit Emre Seçgin
