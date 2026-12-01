from rest_framework.test import APITestCase

LIST = "/api/v1/workshops/"


class WorkshopApiTests(APITestCase):
    def login(self, username="student"):
        response = self.client.post(
            "/api/v1/auth/token/", {"username": username, "password": "pbp-quiz3"}, format="json"
        )
        self.assertEqual(response.status_code, 200)
        token = response.json()["token"]
        self.client.credentials(HTTP_AUTHORIZATION=f"Token {token}")

    def payload(self, **changes):
        data = {
            "title": "Herb Spiral",
            "category": "Planting",
            "price": "5000.50",
            "date": "2030-01-01",
            "capacity": 10,
            "is_online": False,
            "description": "",
        }
        data.update(changes)
        return data

    def test_list_is_public_and_price_is_a_string(self):
        response = self.client.get(LIST)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 4)
        self.assertIsInstance(response.json()[0]["price"], str)

    def test_filter_by_category(self):
        response = self.client.get(LIST, {"category": "Seeds"})
        self.assertEqual([w["category"] for w in response.json()], ["Seeds"])

    def test_create_needs_token(self):
        self.assertEqual(self.client.post(LIST, self.payload(), format="json").status_code, 401)
        self.login()
        response = self.client.post(LIST, self.payload(), format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json()["host"], "student")

    def test_create_validates(self):
        self.login()
        response = self.client.post(
            LIST, self.payload(capacity=0, date="2020-01-01", price="-1"), format="json"
        )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(set(response.json()), {"capacity", "date", "price"})

    def test_only_host_can_delete(self):
        workshops = self.client.get(LIST).json()
        others = next(w for w in workshops if w["host"] == "gardener")
        mine = next(w for w in workshops if w["host"] == "student")
        self.login()
        self.assertEqual(self.client.delete(f"{LIST}{others['id']}/").status_code, 403)
        self.assertEqual(self.client.delete(f"{LIST}{mine['id']}/").status_code, 204)

    def test_wrong_password(self):
        response = self.client.post(
            "/api/v1/auth/token/", {"username": "student", "password": "nope"}, format="json"
        )
        self.assertEqual(response.status_code, 400)
