const express = require("express");
const mysql = require("mysql2");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

//MySQL Connection
const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "kachra",
  database: "ecommerce"
});

db.connect(err => {
  if (err) throw err;
  console.log("MySQL Connected...");
});

// ==========================
// PRODUCTS
// ==========================
app.get("/products", (req, res) => {
  db.query("SELECT * FROM products", (err, result) => {
    if (err) throw err;
    res.json(result);
  });
});

// ==========================
// ADD TO CART
// ==========================
app.post("/cart", (req, res) => {
  const { user_id, product_id, quantity } = req.body;

  db.query(
    "CALL AddToCart(?, ?, ?)",
    [user_id, product_id, quantity],
    (err) => {
      if (err) {
        console.error(err);
        return res.status(500).send("Error adding to cart");
      }
      res.send("Added to cart");
    }
  );
});

// ==========================
// VIEW CART
// ==========================
app.get("/cart/:user_id", (req, res) => {
  const userId = req.params.user_id;

  db.query(
    "CALL GetCart(?)",
    [userId],
    (err, result) => {
      if (err) throw err;

      // MySQL returns nested array for procedures
      res.json(result[0]);
    }
  );
});

// ==========================
// UPDATE QUANTITY
// ==========================
app.put("/cart", (req, res) => {
  const { user_id, product_id, quantity } = req.body;

  db.query(
    "CALL UpdateQuantity(?, ?, ?)",
    [user_id, product_id, quantity],
    (err) => {
      if (err) throw err;
      res.send("Quantity updated");
    }
  );
});

// ==========================
// REMOVE ITEM
// ==========================
app.delete("/cart", (req, res) => {
  const { user_id, product_id } = req.body;

  db.query(
    "CALL RemoveFromCart(?, ?)",
    [user_id, product_id],
    (err) => {
      if (err) throw err;
      res.send("Item removed");
    }
  );
});

// ==========================
// CHECKOUT (Cursor + Loop)
// ==========================
app.post("/checkout", (req, res) => {
  const { user_id } = req.body;

  db.query(
    "CALL Checkout(?)",
    [user_id],
    (err) => {
      if (err) throw err;
      res.send("Order placed successfully");
    }
  );
});

// ==========================
// LOGIN
// ==========================
app.post("/login", (req, res) => {
  const { username, password } = req.body;

  db.query(
    "CALL Login(?, ?)",
    [username, password],
    (err, result) => {
      if (err) throw err;

      if (result[0].length > 0) {
        res.json({
          success: true,
          user: result[0][0]
        });
      } else {
        res.json({ success: false });
      }
    }
  );
});

// ==========================
// REGISTER
// ==========================
app.post("/register", (req, res) => {
  const {name,email,password } = req.body;

  db.query(
    "CALL Signup(?, ?, ?)",
    [name,email,password],
    (err) => {
      if (err) throw err;
      res.send("User registered");
    }
  );
});

// ==========================
// Clear Cart
// ==========================
app.post("/clear-cart", (req, res) => {
  const { user_id } = req.body;

  const sql = "DELETE FROM cart WHERE user_id = ?";

  db.query(sql, [user_id], (err) => {
    if (err) throw err;
    res.send("Cart cleared");
  });
});

// ==========================
// START SERVER
// ==========================
app.listen(3000, () => {
  console.log("Server running on port 3000");
});