import { application } from "controllers/application"
import DialogController from "controllers/dialog_controller"
import PhotoController from "controllers/photo_controller"

application.register("dialog", DialogController)
application.register("photo", PhotoController)
