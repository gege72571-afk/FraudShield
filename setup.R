# الحصول على مسار المشروع الحالي
project_path <- getwd()

# أسماء المجلدات التي يحتاجها المشروع
folders <- c(
  "config",
  "data/raw",
  "data/processed",
  "data/sample",
  "database",
  "R",
  "modules",
  "models/saved",
  "www/images",
  "reports",
  "tests",
  "logs"
)

# إنشاء المجلدات
for (folder in folders) {
  
  dir.create(
    file.path(project_path, folder),
    recursive = TRUE,
    showWarnings = FALSE
  )
  
}

# رسالة تأكيد
cat("FraudShield project folders created successfully!\n")

# عرض المجلدات
list.files(project_path)