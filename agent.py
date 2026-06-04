# -*- coding: utf-8 -*-
"""
وكيل التحكم والأتمتة الذكي لنظام ويندوز - أبو ماجد (نسخة Antigravity المحلية)
هذا السكربت صمم ليعمل في الخلفية ويستمع للأوامر القادمة من Firebase Realtime Database
ويمكن تحويله إلى ملف EXE مستقل باستخدام PyInstaller.
"""

import os
import sys
import time
import json
import logging
import subprocess
import base64
from io import BytesIO
import threading

# إعداد السجلات (Logging) لتتبع العمليات والأخطاء
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("agent_activity.log", encoding="utf-8"),
        logging.StreamHandler(sys.stdout)
    ]
)

# محاولة استيراد المكتبات الخارجية المطلوبة والتعامل مع عدم وجودها
try:
    import pyautogui
    # إعداد وضع الأمان لـ PyAutoGUI لمنع خروج الماوس عن السيطرة
    pyautogui.FAILSAFE = True
    pyautogui.PAUSE = 1.0
except ImportError:
    logging.warning("مكتبة pyautogui غير مثبتة. يرجى تثبيتها عبر: pip install pyautogui")

try:
    import cv2
    import numpy as np
except ImportError:
    logging.warning("مكتبة opencv-python غير مثبتة. يرجى تثبيتها عبر: pip install opencv-python")

try:
    from PIL import Image, ImageGrab
except ImportError:
    logging.warning("مكتبة pillow غير مثبتة. يرجى تثبيتها عبر: pip install pillow")

try:
    import firebase_admin
    from firebase_admin import credentials, db, storage
except ImportError:
    logging.error("مكتبة firebase-admin غير مثبتة! يرجى تثبيتها عبر: pip install firebase-admin")
    sys.exit(1)

try:
    from selenium import webdriver
    from selenium.webdriver.chrome.service import Service
    from selenium.webdriver.common.by import By
    from selenium.webdriver.chrome.options import Options
except ImportError:
    logging.warning("مكتبة selenium غير مثبتة. يرجى تثبيتها عبر: pip install selenium")


# =====================================================================
# الإعدادات والتهيئة الأساسية
# =====================================================================

CONFIG_FILE = "config.json"
CREDENTIALS_FILE = "firebase_credentials.json"

# الإعدادات الافتراضية
default_config = {
    "databaseURL": "https://your-firebase-project-default.firebaseio.com/",
    "storageBucket": "your-firebase-project.appspot.com",
    "uid": "abu_majed_user"  # معرف المستخدم الافتراضي
}

# تحميل أو إنشاء ملف الإعدادات
if os.path.exists(CONFIG_FILE):
    with open(CONFIG_FILE, 'r', encoding='utf-8') as f:
        config = json.load(f)
else:
    config = default_config
    with open(CONFIG_FILE, 'w', encoding='utf-8') as f:
        json.dump(config, f, indent=4, ensure_ascii=False)
    logging.info(f"تم إنشاء ملف إعدادات افتراضي: {CONFIG_FILE}. يرجى تحديث رابط قاعدة البيانات.")

# تهيئة Firebase
firebase_app = None
db_listener = None

def init_firebase():
    global firebase_app
    if not os.path.exists(CREDENTIALS_FILE):
        logging.error(f"لم يتم العثور على ملف الاعتمادات: {CREDENTIALS_FILE}! يرجى وضعه بجانب السكربت.")
        print(f"\n[خطأ] يرجى وضع ملف {CREDENTIALS_FILE} في نفس المجلد وتشغيل البرنامج مجدداً.\n")
        return False
    
    try:
        cred = credentials.Certificate(CREDENTIALS_FILE)
        firebase_app = firebase_admin.initialize_app(cred, {
            'databaseURL': config["databaseURL"],
            'storageBucket': config["storageBucket"]
        })
        logging.info("تم الاتصال بـ Firebase بنجاح!")
        return True
    except Exception as e:
        logging.error(f"فشل الاتصال بـ Firebase: {str(e)}")
        return False


# =====================================================================
# أدوات الأتمتة والتحكم (Agent Tools)
# =====================================================================

def tool_capture_screenshot(cmd_id):
    """
    أداة التقاط صورة الشاشة وتحويلها إلى Base64 لإرسالها فورياً لقاعدة البيانات
    """
    logging.info("بدء التقاط صورة الشاشة...")
    try:
        # التقاط كامل الشاشة
        screenshot = ImageGrab.grab()
        buffered = BytesIO()
        screenshot.save(buffered, format="JPEG", quality=75) # جودة متوسطة لسرعة النقل
        img_str = base64.b64encode(buffered.getvalue()).decode('utf-8')
        
        logging.info("تم التقاط الصورة وتحويلها بنجاح.")
        return {
            "status": "success",
            "image_data": img_str, # يتم إرسالها للتطبيق لعرضها مباشرة
            "message": "تم التقاط الصورة بنجاح"
        }
    except Exception as e:
        logging.error(f"خطأ أثناء التقاط الصورة: {str(e)}")
        return {"status": "error", "message": f"فشل التقاط الصورة: {str(e)}"}


def tool_execute_terminal(command):
    """
    أداة تشغيل أوامر سطر الأوامر (Command Prompt / Powershell)
    """
    logging.info(f"تنفيذ الأمر في التيرمينال: {command}")
    try:
        # تشغيل الأمر والتقاط المخرجات والأخطاء
        result = subprocess.run(
            command,
            shell=True,
            capture_output=True,
            text=True,
            timeout=60,
            encoding='utf-8',
            errors='ignore'
        )
        
        output = result.stdout
        error_output = result.stderr
        
        logging.info("تم تنفيذ الأمر بنجاح.")
        return {
            "status": "success" if result.returncode == 0 else "failed",
            "exit_code": result.returncode,
            "stdout": output,
            "stderr": error_output
        }
    except subprocess.TimeoutExpired:
        logging.warning("انتهت مهلة تشغيل الأمر (60 ثانية).")
        return {"status": "error", "message": "انتهت مهلة تشغيل الأمر"}
    except Exception as e:
        logging.error(f"حدث خطأ أثناء تشغيل الأمر: {str(e)}")
        return {"status": "error", "message": str(e)}


def tool_web_automate(url, search_query=None):
    """
    أداة أتمتة متصفح الويب (Selenium) لفتح المواقع والبحث والتعامل مع النماذج
    """
    logging.info(f"بدء أتمتة الويب للموقع: {url}")
    driver = None
    try:
        chrome_options = Options()
        chrome_options.add_argument("--start-maximized")
        # تشغيل المتصفح بوضع غير مرئي إذا كنت تفضل ذلك، نجعله مرئياً افتراضياً ليرى المستخدم ما يحدث
        # chrome_options.add_argument("--headless")
        
        driver = webdriver.Chrome(options=chrome_options)
        driver.get(url)
        time.sleep(3) # انتظار التحميل
        
        # إذا كان هناك نص للبحث
        if search_query:
            logging.info(f"البحث عن: {search_query}")
            # محاولة العثور على حقل البحث الشائع (مثل Google أو حقول البحث العامة)
            search_box = None
            for selector in ["q", "search", "query", "input[type='search']", "input[name='q']"]:
                try:
                    if "[" in selector:
                        search_box = driver.find_element(By.CSS_SELECTOR, selector)
                    else:
                        search_box = driver.find_element(By.NAME, selector)
                    if search_box:
                        break
                except:
                    continue
            
            if search_box:
                search_box.send_keys(search_query)
                search_box.submit()
                time.sleep(4)
            else:
                logging.warning("لم يتم العثور على مربع البحث تلقائياً.")
        
        # التقاط صورة للمتصفح للتوثيق
        screenshot_path = "web_temp.png"
        driver.save_screenshot(screenshot_path)
        with open(screenshot_path, "rb") as image_file:
            encoded_image = base64.b64encode(image_file.read()).decode('utf-8')
        
        # تنظيف الملف المؤقت
        if os.path.exists(screenshot_path):
            os.remove(screenshot_path)
            
        driver.quit()
        return {
            "status": "success",
            "message": f"تم فتح الموقع بنجاح وإجراء الأتمتة المبدئية",
            "screenshot": encoded_image
        }
    except Exception as e:
        if driver:
            driver.quit()
        logging.error(f"خطأ في أتمتة الويب: {str(e)}")
        return {"status": "error", "message": f"خطأ في أتمتة الويب: {str(e)}"}


def tool_gui_illustrator_control(action, target_image_base64=None, text_to_type=None):
    """
    أداة التحكم البصري وواجهات التطبيقات مثل Adobe Illustrator باستخدام OpenCV و PyAutoGUI
    الـ action يمكن أن يكون:
    - 'open_app': لفتح التطبيق من مساره الافتراضي.
    - 'click_target': للبحث بصرياً عن زر أو أيقونة محددة والضغط عليها.
    - 'shortcut': لإرسال اختصارات لوحة المفاتيح.
    """
    logging.info(f"أداة الواجهة الرسومية: تنفيذ الإجراء {action}")
    
    # مسار تشغيل الستريتور الافتراضي (يمكن تغييره بناءً على نسخة جهاز أبو ماجد)
    illustrator_path = r"C:\Program Files\Adobe\Adobe Illustrator 2020\Support Files\Contents\Windows\Illustrator.exe"
    
    try:
        if action == "open_app":
            # التحقق أولاً من وجود الاختصار أو الملف
            if os.path.exists(illustrator_path):
                subprocess.Popen(illustrator_path)
                time.sleep(8) # الانتظار لفتح التطبيق الثقيل
                return {"status": "success", "message": "تم تشغيل Adobe Illustrator ويجري تحميل الواجهة"}
            else:
                # محاولة فتحه عبر نظام التشغيل كأمر عام
                subprocess.Popen("start illustrator", shell=True)
                time.sleep(8)
                return {"status": "success", "message": "تم إرسال أمر فتح Illustrator للنظام"}
                
        elif action == "click_target" and target_image_base64:
            # فك تشفير الصورة المستهدفة (مثال: أيقونة أداة الفرشاة أو القلم)
            target_bytes = base64.b64decode(target_image_base64)
            target_np = np.frombuffer(target_bytes, dtype=np.uint8)
            template = cv2.imdecode(target_np, cv2.IMREAD_COLOR)
            
            # التقاط صورة الشاشة الحالية
            screen = ImageGrab.grab()
            screen_np = np.array(screen)
            screen_bgr = cv2.cvtColor(screen_np, cv2.COLOR_RGB2BGR)
            
            # البحث عن التطابق البصري (CV Template Matching)
            res = cv2.matchTemplate(screen_bgr, template, cv2.TM_CCOEFF_NORMED)
            threshold = 0.8 # نسبة دقة التطابق 80%
            loc = np.where(res >= threshold)
            
            # التحقق من وجود نتائج تطابق
            pts = list(zip(*loc[::-1]))
            if pts:
                # أخذ أول نقطة تطابق
                pt = pts[0]
                # حساب المنتصف للضغط عليه
                h, w, _ = template.shape
                center_x = int(pt[0] + w/2)
                center_y = int(pt[1] + h/2)
                
                # تحريك الماوس والضغط
                pyautogui.moveTo(center_x, center_y, duration=0.5)
                pyautogui.click()
                logging.info(f"تم العثور على الهدف والضغط عليه في الإحداثيات: {center_x}, {center_y}")
                return {"status": "success", "message": f"تم الضغط على الهدف البصري بنجاح في الإحداثيات {center_x}, {center_y}"}
            else:
                logging.warning("لم يتم العثور على الأيقونة المستهدفة على الشاشة.")
                return {"status": "failed", "message": "لم يتم العثور على الأيقونة المستهدفة على الشاشة"}
                
        elif action == "shortcut" and text_to_type:
            # تنفيذ اختصار مثل ctrl+n أو ctrl+z أو كتابة نصوص
            keys = text_to_type.split("+")
            if len(keys) > 1:
                # إرسال مفتاح مركب (مثال: ['ctrl', 'n'])
                pyautogui.hotkey(*keys)
            else:
                # كتابة نص عادي أو ضغط زر مفرد
                pyautogui.write(text_to_type)
            return {"status": "success", "message": f"تم إرسال الاختصار أو النص: {text_to_type}"}
            
        else:
            return {"status": "error", "message": f"الإجراء {action} غير مدعوم أو يفتقد للبيانات"}
            
    except Exception as e:
        logging.error(f"خطأ في أتمتة واجهة Illustrator: {str(e)}")
        return {"status": "error", "message": str(e)}


def tool_system_diagnostic():
    """
    أداة فحص حالة الجهاز الأساسية والمجلدات والمنافذ النشطة
    """
    logging.info("تشغيل فحص تشخيصات النظام...")
    try:
        # فحص المنافذ المفتوحة والخدمات النشطة
        netstat_result = subprocess.run("netstat -an | findstr LISTENING", shell=True, capture_output=True, text=True)
        active_ports = netstat_result.stdout[:500] # نأخذ عينة لتوفير المساحة
        
        # معلومات المعالج والذاكرة عبر wmic
        cpu_query = subprocess.run("wmic cpu get Name", shell=True, capture_output=True, text=True)
        cpu_name = cpu_query.stdout.replace("Name", "").strip()
        
        diagnostic_info = {
            "status": "success",
            "cpu": cpu_name,
            "ports_listening_sample": active_ports,
            "current_dir": os.getcwd(),
            "time": time.strftime("%Y-%m-%d %H:%M:%S")
        }
        return diagnostic_info
    except Exception as e:
        logging.error(f"فشل تشخيص النظام: {str(e)}")
        return {"status": "error", "message": str(e)}


def tool_execute_python_code(code):
    """
    المحرك البرمجي الديناميكي - لتشغيل أي كود بايثون مرسل من الذكاء الاصطناعي
    مما يسمح للوكيل بتعلم وتطبيق أي وظيفة فورية على حاسوبك!
    """
    logging.info("بدء تشغيل كود بايثون ديناميكي...")
    # حجز بيئة عمل محلية ومخرجات الكود
    global_vars = {
        "pyautogui": pyautogui,
        "cv2": cv2,
        "np": np,
        "subprocess": subprocess,
        "os": os,
        "time": time,
        "sys": sys
    }
    local_vars = {}
    
    # تحويل مخرجات الكود لعرضها لاحقاً
    import io
    from contextlib import redirect_stdout, redirect_stderr
    
    f_stdout = io.StringIO()
    f_stderr = io.StringIO()
    
    try:
        # تنفيذ الكود الديناميكي بأمان نسبي داخل بيئة تحكم
        with redirect_stdout(f_stdout), redirect_stderr(f_stderr):
            exec(code, global_vars, local_vars)
            
        stdout_output = f_stdout.getvalue()
        stderr_output = f_stderr.getvalue()
        
        logging.info("تم تنفيذ الكود الديناميكي.")
        return {
            "status": "success",
            "stdout": stdout_output,
            "stderr": stderr_output,
            "returned_variables": {k: str(v) for k, v in local_vars.items() if not k.startswith('_')}
        }
    except Exception as e:
        logging.error(f"خطأ أثناء تشغيل الكود الديناميكي: {str(e)}")
        return {
            "status": "error",
            "message": str(e),
            "stdout": f_stdout.getvalue(),
            "stderr": f_stderr.getvalue() + "\n" + str(e)
        }


# =====================================================================
# إدارة دورة حياة الأوامر والموافقات في Firebase
# =====================================================================

def wait_for_approval(cmd_id, message):
    """
    يقوم هذا التابع بتعليق التنفيذ حتى يضغط أبو ماجد على خيار الموافقة في الجوال
    """
    uid = config["uid"]
    ref_approval = db.reference(f"users/{uid}/approvals/{cmd_id}")
    
    # نكتب طلب الموافقة والرسالة التوضيحية
    ref_approval.set({
        "status": "WAITING",
        "message": message,
        "timestamp": time.time()
    })
    
    logging.info(f"بانتظار موافقة المستخدم للأمر {cmd_id}: {message}")
    
    # حلقة مراقبة الرد
    for _ in range(120): # مهلة دقيقتين للموافقة
        data = ref_approval.get()
        if data and isinstance(data, dict):
            status = data.get("status")
            if status == "APPROVED":
                logging.info(f"تمت الموافقة من قبل المستخدم على الأمر {cmd_id}")
                return True
            elif status == "DENIED":
                logging.info(f"تم رفض الأمر {cmd_id} من قبل المستخدم")
                return False
        time.sleep(1)
        
    # انتهاء المهلة دون رد
    ref_approval.update({"status": "TIMEOUT"})
    logging.warning(f"انتهت مهلة الموافقة للأمر {cmd_id}")
    return False


def process_command(event):
    """
    التابع الرئيسي لمعالجة البيانات عند وصول أمر جديد من Firebase
    """
    # نتجاهل التغييرات الفارغة أو المسارات غير الصحيحة
    if event.data is None:
        return

    # استخراج البيانات ومسار العملية
    path = event.path
    data = event.data
    
    # طباعة الحدث للتأكد
    logging.info(f"تلقي إشعار تغيير في المسار: {path}")
    
    # إذا كان التحديث لمجموعة أوامر كاملة أو أمر محدد
    if path == "/":
        # تحديث أولي لكافة الأوامر
        for cmd_id, cmd_data in data.items():
            if isinstance(cmd_data, dict) and cmd_data.get("status") == "pending":
                threading.Thread(target=execute_single_command, args=(cmd_id, cmd_data)).start()
    else:
        # أمر مفرد مضاف حديثاً
        cmd_id = path.strip("/")
        if isinstance(data, dict) and data.get("status") == "pending":
            threading.Thread(target=execute_single_command, args=(cmd_id, data)).start()


def execute_single_command(cmd_id, cmd_data):
    """
    تشغيل وتدبير أمر مفرد في خيط مستقل لمنع تجميد البرنامج الرئيسي
    """
    uid = config["uid"]
    ref_cmd = db.reference(f"users/{uid}/commands/{cmd_id}")
    ref_resp = db.reference(f"users/{uid}/responses/{cmd_id}")
    
    # تحديث حالة الأمر إلى "قيد المعالجة"
    ref_cmd.update({"status": "processing"})
    logging.info(f"بدء تنفيذ الأمر: [{cmd_id}] من نوع [{cmd_data.get('type')}]")
    
    # التحقق مما إذا كان الأمر يحتاج إلى موافقة مسبقة
    requires_approval = cmd_data.get("requires_approval", False)
    if requires_approval:
        approval_msg = cmd_data.get("approval_message", "هل توافق على تشغيل هذه العملية؟")
        approved = wait_for_approval(cmd_id, approval_msg)
        if not approved:
            # تم الرفض أو انتهت المهلة
            ref_cmd.update({"status": "rejected"})
            ref_resp.set({
                "status": "rejected",
                "message": "تم رفض العملية من قبل المستخدم أو انتهت مهلة الانتظار.",
                "timestamp": time.time()
            })
            return
            
    cmd_type = cmd_data.get("type")
    params = cmd_data.get("params", {})
    result = None
    
    # توجيه الأمر للأداة المناسبة
    if cmd_type == "screenshot":
        result = tool_capture_screenshot(cmd_id)
        
    elif cmd_type == "terminal":
        command = params.get("command")
        if command:
            result = tool_execute_terminal(command)
        else:
            result = {"status": "error", "message": "المعامل 'command' مفقود"}
            
    elif cmd_type == "web_automate":
        url = params.get("url")
        query = params.get("query")
        if url:
            result = tool_web_automate(url, query)
        else:
            result = {"status": "error", "message": "المعامل 'url' مفقود"}
            
    elif cmd_type == "gui_illustrator":
        action = params.get("action")
        target_img = params.get("target_image")
        text = params.get("text")
        if action:
            result = tool_gui_illustrator_control(action, target_img, text)
        else:
            result = {"status": "error", "message": "المعامل 'action' مفقود"}
            
    elif cmd_type == "execute_python":
        code = params.get("code")
        if code:
            result = tool_execute_python_code(code)
        else:
            result = {"status": "error", "message": "كود البايثون 'code' مفقود"}
            
    elif cmd_type == "system_check":
        result = tool_system_diagnostic()
        
    else:
        result = {"status": "error", "message": f"نوع الأمر غير معروف: {cmd_type}"}
        
    # كتابة النتيجة النهائية وتحديث حالة الأمر
    ref_cmd.update({"status": "completed"})
    ref_resp.set({
        "timestamp": time.time(),
        "result": result
    })
    logging.info(f"اكتمل تنفيذ الأمر [{cmd_id}] وتم إرسال النتائج بنجاح.")


def start_listening():
    """
    بدء الاستماع في الوقت الفعلي للتغييرات في قاعدة البيانات
    """
    global db_listener
    uid = config["uid"]
    ref_path = f"users/{uid}/commands"
    
    logging.info(f"بدء الاستماع لقاعدة البيانات على المسار: {ref_path}")
    db_listener = db.reference(ref_path).listen(process_command)


# =====================================================================
# نقطة الدخول والتشغيل الرئيسية
# =====================================================================

if __name__ == "__main__":
    print("=" * 60)
    print("  وكيل التحكم والأتمتة الذكي لنظام ويندوز - أبو ماجد (نشط)")
    print("=" * 60)
    
    # تهيئة الاتصال
    if not init_firebase():
        print("[خطأ] يرجى إعداد الاتصال بقاعدة البيانات أولاً.")
        logging.error("أوقف الوكيل بسبب فشل التهيئة.")
        sys.exit(1)
        
    logging.info("تم تشغيل الوكيل بنجاح وهو الآن مستعد لتلقي الأوامر...")
    print("\n[جاهز للعمل] الوكيل يعمل الآن في الخلفية...")
    print("اضغط Ctrl+C لإيقاف تشغيل البرنامج.\n")
    
    start_listening()
    
    # الحفاظ على تشغيل السكربت الرئيسي
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\nإيقاف تشغيل البرنامج...")
        logging.info("تم إيقاف الوكيل يدوياً.")
        sys.exit(0)
