public class fromJSON{
	public cls_coord coord;
	public cls_weather[] weather;
	public String base;	//stations
	public cls_main main;
	public Integer visibility;	//10000
	public cls_wind wind;
	public cls_clouds clouds;
	public Integer dt;	//1774713485
	public cls_sys sys;
	public Integer timezone;	//7200
	public Integer id;	//268743
	public String name;	//Ra’s Bayrūt
	public Integer cod;	//200
	class cls_coord {
		public Integer lon;	//35
		public Integer lat;	//34
	}
	class cls_weather {
		public Integer id;	//803
		public String main;	//Clouds
		public String description;	//broken clouds
		public String icon;	//04n
	}
	class cls_main {
		public Double temp;	//17.42
		public Double feels_like;	//17.07
		public Double temp_min;	//17.42
		public Double temp_max;	//17.42
		public Integer pressure;	//1012
		public Integer humidity;	//71
		public Integer sea_level;	//1012
		public Integer grnd_level;	//1012
	}
	class cls_wind {
		public Double speed;	//3.3
		public Integer deg;	//183
		public Double gust;	//3.73
	}
	class cls_clouds {
		public Integer all;	//61
	}
	class cls_sys {
		public String country;	//LB
		public Integer sunrise;	//1774668788
		public Integer sunset;	//1774713416
	}
	public static fromJSON parse(String json){
		return (fromJSON) System.JSON.deserialize(json, fromJSON.class);
	}

	static testMethod void testParse() {
		String json=		'{'+
		'    "coord": {'+
		'        "lon": 35,'+
		'        "lat": 34'+
		'    },'+
		'    "weather": ['+
		'        {'+
		'            "id": 803,'+
		'            "main": "Clouds",'+
		'            "description": "broken clouds",'+
		'            "icon": "04n"'+
		'        }'+
		'    ],'+
		'    "base": "stations",'+
		'    "main": {'+
		'        "temp": 17.42,'+
		'        "feels_like": 17.07,'+
		'        "temp_min": 17.42,'+
		'        "temp_max": 17.42,'+
		'        "pressure": 1012,'+
		'        "humidity": 71,'+
		'        "sea_level": 1012,'+
		'        "grnd_level": 1012'+
		'    },'+
		'    "visibility": 10000,'+
		'    "wind": {'+
		'        "speed": 3.3,'+
		'        "deg": 183,'+
		'        "gust": 3.73'+
		'    },'+
		'    "clouds": {'+
		'        "all": 61'+
		'    },'+
		'    "dt": 1774713485,'+
		'    "sys": {'+
		'        "country": "LB",'+
		'        "sunrise": 1774668788,'+
		'        "sunset": 1774713416'+
		'    },'+
		'    "timezone": 7200,'+
		'    "id": 268743,'+
		'    "name": "Ra’s Bayrūt",'+
		'    "cod": 200'+
		'}';
		fromJSON obj = parse(json);
		System.assert(obj != null);
	}
}