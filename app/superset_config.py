import os
SECRET_KEY = os.environ["SECRET_KEY"]
SQLALCHEMY_DATABASE_URI = "postgresql+psycopg2://meta:" + os.environ["META_PASS"] + "@meta:5432/superset"
APP_NAME = "DonnÉlite"
BABEL_DEFAULT_LOCALE = "fr"
LANGUAGES = {"fr": {"flag":"fr","name":"Français"}, "en":{"flag":"us","name":"English"}}
WTF_CSRF_ENABLED = True
