(ns spatial.core
  (:require [compojure.core :refer :all]
            [compojure.route :as route]
            [cheshire.core :as json]
            [ring.middleware.cors :refer [wrap-cors]])
  (:import (com.sun.jna Native Pointer Function)
           (spatial SpatialNative)))

(def native-lib (SpatialNative.))

(defn get-identity-matrix []
  (let [arr (double-array 16)]
    (.get_identity native-lib arr)
    (vec arr)))

(defn get-translation [tx ty tz]
  (let [arr (double-array 16)]
    (.get_translation native-lib tx ty tz arr)
    (vec arr)))

(defn get-rotation-z [angle]
  (let [arr (double-array 16)]
    (.get_rotation_z native-lib arr)
    (vec arr)))

(defn get-scale [sx sy sz]
  (let [arr (double-array 16)]
    (.get_scale native-lib sx sy sz arr)
    (vec arr)))

(defn create-transform [tx ty tz rx ry rz sx sy sz]
  (let [arr (double-array 16)]
    (.create_transform native-lib tx ty tz rx ry rz sx sy sz arr)
    (vec arr)))

(defn compute-field [nx ny center-x center-y sigma]
  (let [size (* nx ny)
        arr (double-array size)]
    (.compute_field native-lib nx ny center-x center-y sigma arr)
    (vec arr)))

(defn compute-animated-grid [nx ny spacing time amplitude frequency]
  (let [size (* nx ny 3)
        arr (double-array size)]
    (.compute_animated_grid native-lib nx ny spacing time amplitude frequency arr)
    (vec arr)))

(defroutes app-routes
  (GET "/api/identity" [] (json/generate-string {:matrix (get-identity-matrix)}))
  
  (GET "/api/translate/:x/:y/:z" [x y z]
    (json/generate-string {:matrix (get-translation (Double/parseDouble x)
                                                    (Double/parseDouble y)
                                                    (Double/parseDouble z))}))
  
  (GET "/api/rotate-z/:angle" [angle]
    (json/generate-string {:matrix (get-rotation-z (Double/parseDouble angle))}))
  
  (GET "/api/scale/:x/:y/:z" [x y z]
    (json/generate-string {:matrix (get-scale (Double/parseDouble x)
                                              (Double/parseDouble y)
                                              (Double/parseDouble z))}))
  
  (GET "/api/transform" request
    (let [params (:params request)
          tx (or (get params "tx") (get params :tx) 0.0)
          ty (or (get params "ty") (get params :ty) 0.0)
          tz (or (get params "tz") (get params :tz) 0.0)
          rx (or (get params "rx") (get params :rx) 0.0)
          ry (or (get params "ry") (get params :ry) 0.0)
          rz (or (get params "rz") (get params :rz) 0.0)
          sx (or (get params "sx") (get params :sx) 1.0)
          sy (or (get params "sy") (get params :sy) 1.0)
          sz (or (get params "sz") (get params :sz) 1.0)]
      (json/generate-string
       {:matrix (create-transform (double tx) (double ty) (double tz)
                                  (double rx) (double ry) (double rz)
                                  (double sx) (double sy) (double sz))})))
  
  (GET "/api/field" request
    (let [params (:params request)
          nx (Integer/parseInt (or (get params "nx") (get params :nx) "20"))
          ny (Integer/parseInt (or (get params "ny") (get params :ny) "20"))
          cx (Double/parseDouble (or (get params "cx") (get params :cx) "10.0"))
          cy (Double/parseDouble (or (get params "cy") (get params :cy) "10.0"))
          sigma (Double/parseDouble (or (get params "sigma") (get params :sigma) "5.0"))]
      (json/generate-string
       {:field (compute-field nx ny cx cy sigma)
        :dimensions {:nx nx :ny ny}})))
  
  (GET "/api/grid/animated" request
    (let [params (:params request)
          nx (Integer/parseInt (or (get params "nx") (get params :nx) "20"))
          ny (Integer/parseInt (or (get params "ny") (get params :ny) "20"))
          spacing (Double/parseDouble (or (get params "spacing") (get params :spacing) "1.0"))
          time (Double/parseDouble (or (get params "t") (get params :t) "0.0"))
          amp (Double/parseDouble (or (get params "amp") (get params :amp) "1.0"))
          freq (Double/parseDouble (or (get params "freq") (get params :freq) "0.5"))]
      (json/generate-string
       {:vertices (compute-animated-grid nx ny spacing time amp freq)
        :dimensions {:nx nx :ny ny}})))
  
  (GET "/health" [] {:status 200 :body "OK"})
  
  (route/not-found {:status 404 :body "Not Found"}))

(def handler
  (wrap-cors app-routes #".*" #".*"))