import express from 'express';
import bodyParser from 'body-parser';
import mysql from 'mysql2'
import bcrypt from 'bcryptjs'
import jwt from 'jsonwebtoken'
import argon2 from 'argon2';
import crypto from "crypto";
import * as secp from '@noble/secp256k1';
import {
    getPublicKey
} from '@noble/secp256k1';
import dotenv from 'dotenv';
import {
    v4 as uuidv4
} from 'uuid';
import cors from 'cors'
dotenv.config();


const app = express()

const port = 5000

app.use(cors());

app.use(bodyParser.urlencoded({
    extended: false
}))

app.use(bodyParser.json())
const PUBLIC_KEY_BASE64 = process.env.PUBLIC_KEY_HEX
//MySQL Connection

const pool = mysql.createPool({
    connectionLimit: 10,
    host: 'localhost',
    user: 'root',
    password: '123456',
    database: 'bankvirtual',
    port: 3306
});

const JWT_SECRET = process.env.JWT_SECRET

app.post("/sign-in", async (req, res) => {
    const {
        username,
        password
    } = req.body;
    if (!username || !password) {
        return res.status(400).json({
            message: "Username & password required"
        });
    }

    pool.getConnection((err, connection) => {
        if (err) {
            console.error("DB connection error:", err);
            return res.status(500).json({
                message: "Database connection failed"
            });
        }

        console.log(`Connected as thread ${connection.threadId}`);

        connection.query(
            "SELECT id, username, password_hash FROM users WHERE username = ?",
            [username],
            (err, results) => {
                connection.release();

                if (err) {
                    console.error("Query error:", err);
                    return res.status(500).json({
                        message: "Query failed"
                    });
                }

                if (results.length === 0) {
                    return res.status(401).json({
                        message: "User not found"
                    });
                }

                const user = results[0];

                bcrypt.compare(password, user.password_hash, (err, isMatch) => {
                    if (err) {
                        console.error("Bcrypt error:", err);
                        return res.status(500).json({
                            message: "Error checking password"
                        });
                    }

                    if (!isMatch) {
                        return res.status(401).json({
                            message: "Invalid credentials"
                        });
                    }

                    const token = jwt.sign({
                            userId: user.id,
                            username: user.username
                        },
                        JWT_SECRET, {
                            expiresIn: "1h"
                        }
                    );

                    res.json({
                        userId: user.id,
                        message: `${username} signed in successfully`,
                        token: token,
                    });
                });
            }
        );
    });
});

app.post("/sign-up", async (req, res) => {
    const {
        username,
        full_name,
        password
    } = await req.body

    if (!username || !full_name || !password) {
        return res.status(400).json({
            message: "Fullname, Username & password required"
        })
    }

    pool.getConnection((err, connection) => {
        if (err) {
            console.error("DB connection error:", err)
            return res.status(500).json({
                message: "Database connection failed"
            })
        }

        console.log(`Connected as thread ${connection.threadId}`)

        connection.query(
            "SELECT id FROM users WHERE username = ?",
            [username],
            (err, results) => {
                if (err) {
                    connection.release()
                    console.error("Query error:", err)
                    return res.status(500).json({
                        message: "Query failed"
                    })
                }

                if (results.length > 0) {
                    connection.release()
                    return res.status(400).json({
                        message: "Username already registered"
                    })
                }

                bcrypt.hash(password, 10, (err, password_hash) => {
                    if (err) {
                        connection.release()
                        console.error("Bcrypt error:", err)
                        return res.status(500).json({
                            message: "Error hashing password"
                        })
                    }
                    const id = uuidv4()
                    // ✅ simpan user baru
                    connection.query(
                        "INSERT INTO users (id, username, full_name, password_hash) VALUES (?, ?, ?, ?)",
                        [id, username, full_name, password_hash],
                        (err, result) => {
                            connection.release()

                            if (err) {
                                console.error("Insert error:", err)
                                return res.status(500).json({
                                    message: "Failed to register user"
                                })
                            }

                            res.json({
                                message: `${username} registered successfully`,
                            })
                        }
                    )
                })
            }
        )
    })
})

app.get('/account/:accountNumber/:selectedBank', (req, res) => {
    const {
        accountNumber,
        selectedBank
    } = req.params;

    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];

    if (!token) {
        return res.status(401).json({
            message: "Token JWT dibutuhkan"
        });
    }

    // Verifikasi JWT
    jwt.verify(token, JWT_SECRET, (err, decoded) => {
        if (err) {
            console.error("JWT verification error:", err);
            return res.status(403).json({
                message: "Token tidak valid atau telah kedaluwarsa"
            });
        }

        // Token valid, lanjutkan query ke DB
        pool.getConnection((err, connection) => {
            if (err) {
                console.error("DB connection error:", err);
                return res.status(500).json({
                    message: "Koneksi ke database gagal"
                });
            }

            console.log(`Connected to DB. Thread ID: ${connection.threadId}`);

            const query = `
                SELECT * 
                FROM accounts 
                WHERE account_number = ? AND provider = ?
            `;

            connection.query(query, [accountNumber, selectedBank], (err, results) => {
                connection.release(); // Penting: selalu release koneksi

                if (err) {
                    console.error("Query error:", err);
                    return res.status(500).json({
                        message: "Gagal menjalankan query"
                    });
                }

                if (results.length === 0) {
                    return res.status(404).json({
                        message: "Akun tidak ditemukan"
                    });
                }

                // Berhasil
                return res.status(200).json(results[0]);
            });
        });
    });
});

app.get('/account/user', async (req, res) => {
    const authHeader = req.headers['authorization'];
    const token = authHeader && authHeader.split(' ')[1];
    jwt.verify(token, JWT_SECRET, (err, decoded) => {
        if (err) {
            console.error("JWT verification error:", err);
            return res.status(403).json({
                message: "Token tidak valid atau telah kedaluwarsa"
            });
        }
        pool.getConnection((err, connection) => {
            if (err) {
                console.error("DB connection error:", err);
                return res.status(500).json({
                    message: "Koneksi ke database gagal"
                });
            }

            console.log(`Connected to DB. Thread ID: ${connection.threadId}`);
            const query = `
        SELECT * 
        FROM accounts 
        WHERE user_id = ?
      `;
            connection.query(query, [decoded.userId], (err, results) => {
                connection.release();

                if (err) {
                    console.error("Query error:", err);
                    return res.status(500).json({
                        message: "Gagal menjalankan query"
                    });
                }

                if (results.length === 0) {
                    return res.status(404).json({
                        message: "Akun tidak ditemukan",
                        decoded: "decoded"
                    });
                }
                return res.status(200).json(results[0]);
            });
        });
    });
});


function generateAccountNumber() {
    const prefix = "41";
    const remainingLength = 11;
    let number = prefix;
    for (let i = 0; i < remainingLength; i++) {
        number += Math.floor(Math.random() * 10);
    }
    return number;
}

app.post('/account', async (req, res) => {
    const {
        user_id,
        provider,
        saldo,
        pin,
        type,
        status,
        full_name
    } = await req.body;

    if (!user_id || !provider || !saldo || !pin || !type || !status || !full_name) {
        return res.status(400).json({
            message: "Semua field wajib diisi"
        });
    }

    pool.getConnection(async (err, connection) => {
        if (err) {
            console.error("DB connection error:", err);
            return res.status(500).json({
                message: "Database connection failed"
            });
        }

        const account_number = generateAccountNumber();
        const id = uuidv4();

        try {
            const pin_hash = await bcrypt.hash(String(pin), 8);
            const query = `
                INSERT INTO accounts
                (id, user_id, provider, account_number, full_name, saldo, pin_hash, type, status)
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            `;

            connection.query(
                query,
                [id, user_id, provider, account_number, full_name, saldo, pin_hash, type, status],
                (err, results) => {
                    connection.release(); // selalu dilepas

                    if (err) {
                        console.error("Query error:", err);
                        return res.status(500).json({
                            message: "Query failed"
                        });
                    }

                    res.status(201).json({
                        message: "Akun berhasil ditambahkan",
                        accountId: id,
                        accountNumber: account_number
                    });
                }
            );

        } catch (err) {
            connection.release();
            return res.status(500).json({
                message: `Error ${err}`
            });
        }
    });
});


const RAW_SECRET = "supersecretkey32byteslengthfixed!!";

function normalizeKey(key, length = 32) {
    const buf = Buffer.from(key, "utf8");
    if (buf.length === length) return buf;
    if (buf.length > length) return buf.subarray(0, length);
    const padded = Buffer.alloc(length);
    buf.copy(padded);
    return padded;
}

const SECRET_KEY = normalizeKey(RAW_SECRET, 32); // AES-256

app.put("/account/transfer/:toAccountNumber", async (req, res) => {
    const {
        toAccountNumber
    } = req.params;
    const {
        data,
        signature
    } = req.body;

    console.log(req.body);

    if (!data || !signature) {
        return res.status(400).json({
            status: 400,
            success: false,
            message: "Data and signature required",
        });
    }

    try {
        // 1) Verifikasi HMAC
        const hmac = crypto.createHmac("sha256", SECRET_KEY);
        hmac.update(data);
        const expectedSignature = hmac.digest("hex");

        if (signature !== expectedSignature) {
            return res.status(401).json({
                status: 401,
                success: false,
                message: "Invalid signature",
            });
        }

        // 2) Decode & decrypt AES-GCM
        const buffer = Buffer.from(data, "base64");
        const iv = buffer.subarray(0, 12);
        const ciphertext = buffer.subarray(12);
        const tag = ciphertext.subarray(ciphertext.length - 16);
        const encryptedText = ciphertext.subarray(0, ciphertext.length - 16);

        const decipher = crypto.createDecipheriv("aes-256-gcm", SECRET_KEY, iv);
        decipher.setAuthTag(tag);

        let decrypted = decipher.update(encryptedText, undefined, "utf8");
        decrypted += decipher.final("utf8");
        const payload = JSON.parse(decrypted);

        console.log("✅ Decrypted payload:", payload);

        // ===== START DB TRANSACTION =====
        pool.getConnection((err, connection) => {
            if (err) {
                console.error("DB Connection Error:", err);
                return res.status(500).json({
                    message: "Database connection error"
                });
            }

            connection.beginTransaction(async (err) => {
                if (err) {
                    connection.release();
                    return res.status(500).json({
                        message: "Transaction start failed"
                    });
                }

                try {
                    // Helper untuk promisify query
                    const query = (sql, params = []) =>
                        new Promise((resolve, reject) =>
                            connection.query(sql, params, (err, results) => (err ? reject(err) : resolve(results)))
                        );

                    // 1) Ambil akun pengirim (lock row)
                    const senderRows = await query(
                        "SELECT * FROM accounts WHERE account_number = ? FOR UPDATE",
                        [Number(payload.fromAccountNumber)]
                    );
                    const sender = senderRows[0];
                    if (!sender) {
                        throw new Error("Akun pengirim tidak ditemukan");
                    }

                    // 2) Verifikasi PIN
                    const pinMatch = await bcrypt.compare(payload.pin, sender.pin_hash);
                    if (!pinMatch) {
                        throw new Error("PIN salah");
                    }

                    // 3) Cek saldo
                    if (sender.saldo < payload.amount) {
                        throw new Error("Saldo tidak mencukupi");
                    }

                    // 4) Ambil akun penerima (lock row)
                    const receiverRows = await query(
                        "SELECT * FROM accounts WHERE account_number = ? FOR UPDATE",
                        [toAccountNumber]
                    );
                    const receiver = receiverRows[0];
                    if (!receiver) {
                        throw new Error("Akun penerima tidak ditemukan");
                    }

                    // 5) Update saldo pengirim & penerima
                    await query(
                        "UPDATE accounts SET saldo = saldo - ? WHERE account_number = ?",
                        [payload.amount, Number(payload.fromAccountNumber)]
                    );

                    await query(
                        "UPDATE accounts SET saldo = saldo + ? WHERE account_number = ?",
                        [payload.amount, Number(toAccountNumber)]
                    );

                    // ===============================
                    // 6) Blockchain-like append in `transactions`
                    // ===============================
                    // Ambil prev_hash dari transaksi terakhir (lock)
                    // NOTE: menggunakan SELECT ... FOR UPDATE untuk konsistensi urutan
                    const lastTxRows = await query(
                        "SELECT tx_hash FROM transactions ORDER BY id DESC LIMIT 1 FOR UPDATE"
                    );
                    const prev_hash = (lastTxRows && lastTxRows[0] && lastTxRows[0].tx_hash) ? lastTxRows[0].tx_hash : "0".repeat(64);

                    // Buat data transaction yang akan di-hash
                    const txObj = {
                        from_account: String(payload.fromAccountNumber),
                        to_account: String(toAccountNumber),
                        amount: Number(payload.amount),
                        timestamp: new Date().toISOString(), // not used directly in hash but included
                        prev_hash
                    };

                    // Hitung tx_hash = SHA256( JSON(txObj) + prev_hash ) untuk deterministik
                    const hash = crypto.createHash("sha256");
                    // Pastikan ordering stable: stringify fields in fixed order
                    const hashInput = `${txObj.from_account}|${txObj.to_account}|${txObj.amount}|${txObj.timestamp}|${txObj.prev_hash}`;
                    hash.update(hashInput);
                    const tx_hash = hash.digest("hex"); // 64 hex chars

                    // Insert ke table transactions
                    await query(
                        `INSERT INTO transactions (from_account, to_account, amount, prev_hash, tx_hash)
                         VALUES (?, ?, ?, ?, ?)`,
                        [txObj.from_account, txObj.to_account, txObj.amount, txObj.prev_hash, tx_hash]
                    );

                    // 7) Commit semua perubahan (saldo + transaksi)
                    connection.commit((err) => {
                        if (err) {
                            connection.rollback(() => connection.release());
                            console.error("Commit failed:", err);
                            return res.status(500).json({
                                message: "Commit failed"
                            });
                        }

                        connection.release();
                        return res.status(200).json({
                            status: 200,
                            success: true,
                            message: "Transfer berhasil",
                            data: {
                                from: payload.fromAccountNumber,
                                to: toAccountNumber,
                                amount: payload.amount,
                                tx_hash,
                                prev_hash
                            },
                        });
                    });
                } catch (error) {
                    console.error("❌ Transfer Error:", error);
                    connection.rollback(() => connection.release());
                    // Jika error berasal dari validasi (PIN/saldo/akun), kirim 400/404 sesuai pesan
                    const msg = error.message || "Transfer gagal";
                    if (msg.includes("tidak ditemukan")) {
                        return res.status(404).json({
                            message: msg
                        });
                    } else if (msg.includes("PIN salah") || msg.includes("Saldo tidak mencukupi")) {
                        return res.status(400).json({
                            message: msg
                        });
                    } else {
                        return res.status(500).json({
                            message: "Transfer gagal",
                            error: msg
                        });
                    }
                }
            }); // end beginTransaction
        }); // end getConnection
    } catch (err) {
        console.error("❌ Error decrypting:", err);
        return res.status(500).json({
            status: 500,
            success: false,
            message: `Error ${err.message || err}`,
        });
    }
});

//Listen on environtment port or 5000

app.listen(port, () => {
    console.log(`Listen on port ${port}`)
});