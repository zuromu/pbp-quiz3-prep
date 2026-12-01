from rest_framework.test import APITestCase


class PlantApiTests(APITestCase):
    def test_list_has_seed_data(self):
        response = self.client.get("/api/v1/plants/")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.json()), 5)

    def test_create_plant(self):
        payload = {
            "name": "Mint",
            "category": "Herb",
            "amount": 2,
            "is_indoor": True,
            "planted_on": "2026-12-01",
            "notes": None,
        }
        response = self.client.post("/api/v1/plants/", payload, format="json")
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.json()["name"], "Mint")

    def test_create_rejects_bad_amount(self):
        payload = {"name": "Mint", "category": "Herb", "amount": 0, "planted_on": "2026-12-01"}
        response = self.client.post("/api/v1/plants/", payload, format="json")
        self.assertEqual(response.status_code, 400)
        self.assertIn("amount", response.json())

    def test_detail(self):
        first = self.client.get("/api/v1/plants/").json()[0]
        response = self.client.get(f"/api/v1/plants/{first['id']}/")
        self.assertEqual(response.status_code, 200)
