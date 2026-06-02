import pymysql
import random
from datetime import datetime, timedelta
import time

# 1. 配置本機 SSH Tunnel 轉發鏈路
db_config = {
    'host': '127.0.0.1',        # 本機代理 IP
    'port': 41137,              # 你的正向代理連接埠
    'user': 'mydba',            # 管理員帳號
    'password': '@Iamj6u6bj6',  # 管理員密碼
    'database': 'mydb',
    'autocommit': False         # 🚨 關鍵設定：關閉自動提交，改為手動 Batch 提交
}

try:
    conn = pymysql.connect(**db_config)
    cursor = conn.cursor()
    print("🚀 [連線成功] 已成功對接本機 41137 通道，連線至學校伺服器 Docker 容器！")
except Exception as e:
    print(f"❌ [連線失敗] 請檢查 SSH Tunnel 是否已斷開！錯誤訊息:\n{e}")
    exit()

# 2. 參數設定
start_date = datetime(2023, 1, 1)
statuses = ['Completed', 'Pending', 'Cancelled']
batch_size = 20000          # 調整每一批次的寫入量（太大家中網路會扛不住，太小效率低）
total_records = 5000000     # 總共 500 萬筆

print(f"⏳ 開始生成 {total_records} 筆測試資料...（每 {batch_size} 筆會提交一次硬碟）")
start_time = time.time()
data = []

# 3. 核心生成迴圈
for i in range(1, total_records + 1):
    # 隨機生成 2023 到 2025 年底之間的日期（約 1095 天內）
    rand_days = random.randint(0, 1095)
    curr_date = start_date + timedelta(days=rand_days)
    
    cust_id = random.randint(1, 10000)    # 假設系統有 1 萬名客戶
    prod_id = random.randint(1, 3)        # 🚨 必須對應 products 表已存在的 1, 2, 3 號商品
    amount = round(random.uniform(100, 5000), 2)
    status = random.choice(statuses)
    
    # 暫存到記憶體的 List 中
    data.append((cust_id, prod_id, curr_date.strftime('%Y-%m-%d'), amount, status))
    
    # 達到批次量，觸發一次網路傳輸與寫入
    if i % batch_size == 0:
        cursor.executemany(
            "INSERT INTO orders_large (customer_id, product_id, order_date, amount, status) VALUES (%s, %s, %s, %s, %s)",
            data
        )
        conn.commit()  # 真正寫入遠端硬碟
        
        # 每過 10 萬筆印出一次進度，避免洗版畫面
        if i % 100000 == 0:
            elapsed = time.time() - start_time
            print(f"📈 進度：已成功寫入 {i} / {total_records} 筆... (累計耗時: {elapsed:.2f} 秒)")
        
        data = []  # 清空記憶體，防止 OOM (記憶體溢出)

# 4. 處理剩餘的尾數資料
if data:
    cursor.executemany("INSERT INTO orders_large (customer_id, product_id, order_date, amount, status) VALUES (%s, %s, %s, %s, %s)", data)
    conn.commit()

end_time = time.time()
print(f"\n🎉 [大功告成] 500 萬筆資料全數寫入完畢！")
print(f"⏱️ 總執行時間: {(end_time - start_time) / 60:.2f} 分鐘")

cursor.close()
conn.close()