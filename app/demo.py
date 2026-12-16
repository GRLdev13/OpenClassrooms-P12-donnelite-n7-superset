from superset.app import create_app
import os,json
app=create_app()
with app.app_context():
    from superset import db,security_manager as sm
    from superset.models.core import Database
    from superset.connectors.sqla.models import SqlaTable
    from superset.models.slice import Slice
    from superset.models.dashboard import Dashboard
    from flask_login import login_user
    with app.test_request_context():
        user=sm.find_user(username="demo") or sm.add_user("demo","Démo","DonnÉlite","demo@example.invalid",sm.find_role("Admin"),os.environ["ADMIN_PASS"])
        login_user(user)
        if db.session.query(Dashboard).filter_by(slug="donnelite").first():
            print("Tableau existant conservé")
        else:
            source=db.session.query(Database).filter_by(database_name="N6 DonnÉlite").first()
            if not source:
                source=Database(database_name="N6 DonnÉlite")
                source.set_sqlalchemy_uri("postgresql+psycopg2://lecteur:"+os.environ["BI_PASS"]+"@n6:5432/bi")
                db.session.add(source)
                db.session.flush()
            ds=db.session.query(SqlaTable).filter_by(database_id=source.id,schema="reporting",table_name="activite").first()
            if not ds:
                ds=SqlaTable(database=source,schema="reporting",table_name="activite",owners=[user])
                db.session.add(ds)
                db.session.flush()
                ds.fetch_metadata()
            db.session.commit()
            layout={"DASHBOARD_VERSION_KEY":"v2","ROOT_ID":{"id":"ROOT_ID","type":"ROOT","children":["GRID_ID"]},"GRID_ID":{"id":"GRID_ID","type":"GRID","parents":["ROOT_ID"],"children":["ROW-1"]},"ROW-1":{"id":"ROW-1","type":"ROW","parents":["ROOT_ID","GRID_ID"],"children":[],"meta":{"background":"BACKGROUND_TRANSPARENT"}}}
            charts=[]
            for title,viz,col,width in [("Dossiers traités par mois","echarts_timeseries_bar","mois",7),("Répartition par canal","pie","canal",5)]:
                metric={"expressionType":"SQL","sqlExpression":"SUM(dossiers)","label":"Dossiers","hasCustomLabel":True,"optionName":"metric_sum"}
                params=dict(datasource=f"{ds.id}__table",viz_type=viz,adhoc_filters=[],groupby=[],row_limit=100,color_scheme="supersetColors",show_legend=True)
                if col=="mois":
                    params.update(x_axis=col,metrics=[metric],x_axis_sort="name",x_axis_sort_asc=True,show_value=True)
                else:
                    params.update(groupby=[col],metric=metric,donut=True,show_labels=True,label_type="key_percent",outerRadius=75)
                chart=Slice(slice_name=title,datasource_id=ds.id,datasource_type="table",viz_type=viz,params=json.dumps(params),owners=[user])
                db.session.add(chart)
                db.session.flush()
                charts.append(chart)
                key="CHART-"+str(chart.id)
                layout["ROW-1"]["children"].append(key)
                layout[key]=dict(id=key,type="CHART",children=[],parents=["ROOT_ID","GRID_ID","ROW-1"],meta=dict(chartId=chart.id,width=width,height=55,sliceName=title))
            board=Dashboard(dashboard_title="DonnÉlite — Activité du premier semestre 2026 (démo)",slug="donnelite",published=True,owners=[user],slices=charts,position_json=json.dumps(layout),json_metadata="{}")
            db.session.add(board)
            db.session.commit()
