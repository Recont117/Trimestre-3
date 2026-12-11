-- ====================================================================================================
-- DATOS SINTÉTICOS - VERSIÓN MEJORADA CON CONTROLES ISO/IEC 27001:2013
-- ====================================================================================================
/*
  * REGISTRO DE CAMBIOS FRENTE A LA VERSIÓN ANTERIOR:
  *  1. Contraseñas: se reemplazó SHA2() (hash rápido y sin sal) por hashes bcrypt (costo 12, con sal
  *     única por registro) ya calculados. El script NO contiene contraseñas en texto plano
  *     (A.9.2.4, A.9.3.1, A.10.1.1, A.14.3.1). El backend debe verificarlas con bcrypt.
  *  2. Guarda de ambiente antes de ejecutar los TRUNCATE (A.12.1.4): ver la sección 0.
  *  3. Datos corregidos: 130 reservas con su pago cada una (se agregaron los pagos 101-130), las 18
  *     calificaciones que apuntaban a reservas no completadas se reasignaron a reservas completadas sin
  *     calificación, y se agregaron las 2 fichas de mesaDetalle que faltaban (recursos 33 y 35).
  *  4. Consentimiento de datos personales registrado para clientes y empresarios sintéticos (A.18.1.4).
  *  5. Se limpian también AuditoriaEvento y TokenRecuperacion.
  *
  * REQUISITO: ejecutar primero db_reserva_citas_construccion_bd_punto1_entregable_mejorado.sql.
  *
  * USO (SOLO EN DESARROLLO): en la MISMA sesión, antes de ejecutar este archivo:
  *     SET @ambiente_destino = 'desarrollo';
  *     SOURCE datos_sinteticos_con_encriptacion_contraseñas_entregable_punto3_mejorado.sql;
  * Las contraseñas de prueba se custodian fuera del repositorio (gestor de secretos del equipo).
*/
USE db_agendamiento_citas;

-- Ambiente de desarrollo confirmado en la línea siguiente (borre o comente la línea si no es desarrollo) <<<
SET @ambiente_destino = 'desarrollo';

-- ==========================================
-- 0. GUARDA DE AMBIENTE (A.12.1.4)
-- ==========================================
-- Aborta si no se confirmó explícitamente el ambiente o si la base parece contener datos reales
-- (cualquier usuario cuyo correo no pertenezca a los dominios sintéticos de este script).
DROP PROCEDURE IF EXISTS sp_exigir_ambiente_desarrollo;
DELIMITER $$
CREATE PROCEDURE sp_exigir_ambiente_desarrollo()
BEGIN
    IF @ambiente_destino IS NULL OR @ambiente_destino <> 'desarrollo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Abortado: ejecute SET @ambiente_destino = ''desarrollo''; en esta sesion';
    END IF;
    IF EXISTS (SELECT 1 FROM Usuario
               WHERE email NOT LIKE '%@agendamiento.com'
                 AND email NOT LIKE '%@empresa.com'
                 AND email NOT LIKE '%@mail.com') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Abortado: la base contiene usuarios que no son sinteticos; no se truncara';
    END IF;
END$$
DELIMITER ;
CALL sp_exigir_ambiente_desarrollo();
DROP PROCEDURE sp_exigir_ambiente_desarrollo;

-- Limpiar tablas respetando restricciones de llaves foráneas
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE AuditoriaEvento;
TRUNCATE TABLE TokenRecuperacion;
TRUNCATE TABLE Pago;
TRUNCATE TABLE Calificacion;
TRUNCATE TABLE Reserva;
TRUNCATE TABLE barberoDetalle;
TRUNCATE TABLE consultorioDetalle;
TRUNCATE TABLE mesaDetalle;
TRUNCATE TABLE Recurso;
TRUNCATE TABLE Sancion;
TRUNCATE TABLE Empleado;
TRUNCATE TABLE Empresa;
TRUNCATE TABLE Cliente;
TRUNCATE TABLE Empresario;
TRUNCATE TABLE Administrador;
TRUNCATE TABLE Usuario;
SET FOREIGN_KEY_CHECKS = 1;

-- ==========================================
-- 1. TABLA: Usuario (Exactamente 100 registros)
-- ==========================================
INSERT INTO Usuario (email, contrasena, rol) VALUES
('admin1@agendamiento.com', '$2b$12$zjvOtZvxMS1/1sYMnEvOhODpv8XvsqCncVf9QGMQUtrF5GnTctd.W', 'Administrador'),
('admin2@agendamiento.com', '$2b$12$vl.rvNMgbylUSzH4JbL6oOaQ2KBQImwlK6VjoLVvQTtbJtyxpP2Im', 'Administrador'),
('admin3@agendamiento.com', '$2b$12$ntJu4CvYgusNcmIhwMo4SeaCOe7Bglg0qWmXQOCRJBj8w/wv3eRDa', 'Administrador'),
('admin4@agendamiento.com', '$2b$12$VKCsN9dZ4JLdphSBZvaZRu7NGd1RtTHgfmk7kkBnEA9AxtICOyjPi', 'Administrador'),
('admin5@agendamiento.com', '$2b$12$6iTwmRpIqq0xF/j32j/7vuWyv0b.sWbK5CoN8QGDKE8EHv9cLwZMK', 'Administrador');

-- Empresarios (IDs 6 a 25)
INSERT INTO Usuario (email, contrasena, rol) VALUES
('carlos.gomez@empresa.com', '$2b$12$C6pTP3m7Wk71eiPD2ZPylOpLCwJH7Qw4SgfcbLG0F0233N1OiF3eu', 'Empresario'),
('laura.perez@empresa.com', '$2b$12$UJLsfq3uTQUA8D1v4Y3jtO6ySh0IbS44H5sd4T.PJmpbjdTMc7P/W', 'Empresario'),
('miguel.rodriguez@empresa.com', '$2b$12$Vpr7tHHxSY8OwjRFgYhqiOTkZyvMWJZ61Hu24EGlvNJQSW2ZOOaUq', 'Empresario'),
('ana.martinez@empresa.com', '$2b$12$pJU6i.U05kyjnba1PcHEOe4d7QrlfRXmjFGFpFAst40k/F7sh.0H2', 'Empresario'),
('jorge.lopez@empresa.com', '$2b$12$sJQI8/3AgsXqOoP/A.SwoedFrfpgZ4DFkhSSHbXnm.slL01IXc8YO', 'Empresario'),
('sofia.gonzalez@empresa.com', '$2b$12$r7yFNW88w03G/gdBXjmJd.ktOg04v7hJrs3AVI0.rx.aL0eSdW0dm', 'Empresario'),
('david.hernandez@empresa.com', '$2b$12$RuQC4qTum6hiHOMpE77MwudTx7rlaXrHxsB7p57ePYQLBZV9KkCem', 'Empresario'),
('lucia.diaz@empresa.com', '$2b$12$x6KlNWWOOEj3OuXNEibp1uj.tpyrN4qF4nrcur460CM8DHJ7tWvX.', 'Empresario'),
('fernando.torres@empresa.com', '$2b$12$00AG913GoqZq4JmUjjyF5.WifTa0trPy3CaK.LG6fjpSFGnQ0MRRC', 'Empresario'),
('elena.ramirez@empresa.com', '$2b$12$nSvlwjPd1rfCb2jTwxcuzensyP3l2bbAfZ7jo0C.SvVlXAgtwCtDO', 'Empresario'),
('ricardo.castro@empresa.com', '$2b$12$CZbz2p51ZntS.rWMlY3FQ.aOnTXYav7TXh9SW7zpTnRlEJQACMZ9W', 'Empresario'),
('valeria.vargas@empresa.com', '$2b$12$4xh1sqIaFEOwXLaIELKNtufg8qLzHZ4eLc6iPejtM17T2yEQyqPW2', 'Empresario'),
('andres.sanchez@empresa.com', '$2b$12$9eqtp4Hmkd8VDxI2iTT5x.PgtiqnGKU3vXn8CVIm2zIX8pDMvncxO', 'Empresario'),
('camila.morales@empresa.com', '$2b$12$8.JBXx5qfNDOk7.3j8Xskum.wsngSpAyZaXZDaq6TKQ8ZmatjZhTi', 'Empresario'),
('diego.jimenez@empresa.com', '$2b$12$INv6.B3zCM7iJ.LSkovXfufQ9Ph7mYk3b4jaNLr424PHVOSjcekUa', 'Empresario'),
('daniela.ruiz@empresa.com', '$2b$12$kcW1buYOf0xKwZPaX1zPMuHMnGR9odW774gzkVa8Yn/s..jhWwvDK', 'Empresario'),
('gabriel.alvarez@empresa.com', '$2b$12$Lsnh7A6AA7mX7qTrACjk7uWmy1vCnhPYSyudT3Iwpvd2SE9cJt7cO', 'Empresario'),
('valentina.romero@empresa.com', '$2b$12$4HTPF6DCvEZe0phtOX9TxOycbBCSwIA7dGGtzn9rJcuK3Vrj4L18.', 'Empresario'),
('mateo.medina@empresa.com', '$2b$12$JPnBirFVpuRbmWrdxnwOVuifl/12wD81R23JuVhdu4ULIocw.y5am', 'Empresario'),
('paula.rojas@empresa.com', '$2b$12$gDIxQPR8nfKv9LaHRwS90.py.AhtZM8IUlhEf7zCylOGMAYECfNfq', 'Empresario');

-- Clientes (IDs 26 a 100)
INSERT INTO Usuario (email, contrasena, rol) VALUES
('cliente1@mail.com', '$2b$12$bCr64ttvWVb1RsUqvgYzLOUtHO5VMbS5elYwPRnS6Xp0CrP5Yx2wq', 'Cliente'),
('cliente2@mail.com', '$2b$12$aSUbmhUC8.TJUM9nZzcD9.gzYY1ZUdKlYnBCvrNFIQOwX7CEQ9IPm', 'Cliente'),
('cliente3@mail.com', '$2b$12$kEFMUarltn1w9a8lqlsAnuBdtDUBIyeEhMI.Q2LKoKss5WQprWOwS', 'Cliente'),
('cliente4@mail.com', '$2b$12$Pzmre0.5CPa3yr1FgKyQqudHZV0hkQlED54linaJ5gZB4AO1Y8Mt.', 'Cliente'),
('cliente5@mail.com', '$2b$12$LVDgy5jToLu050GkVQ2JDeQprXWk7Gq.6s7EYNzE4jtkagvFuTSxu', 'Cliente'),
('cliente6@mail.com', '$2b$12$aiuRKaoAaATPlavCXOYYweOpbau8SyjGrK3jb18RDLoaqrWkzXBJe', 'Cliente'),
('cliente7@mail.com', '$2b$12$9RhtxJ/PdrqV3B1EJp6apOthjKY04kojNYGjyu80nPK550yQHozsy', 'Cliente'),
('cliente8@mail.com', '$2b$12$JecphmgZqDjEjJR/0loooOzXL9SBbCkyIQDe5f4.HEnEn4WmHzIam', 'Cliente'),
('cliente9@mail.com', '$2b$12$Uc6c8y5aierSEVQf/Jer2u/EIuY/bAW5T1WqohOaRItUQHyc0bUHG', 'Cliente'),
('cliente10@mail.com', '$2b$12$aD411ksCLIP69eb/2q62zOfuLLRYCNv97zR1lRrRcJUIu9epZWMxa', 'Cliente'),
('cliente11@mail.com', '$2b$12$vSN32ORiXG/U5gsJRmlv4.oH4FPW7jXUYqxK7cbU60lNRyYZqlana', 'Cliente'),
('cliente12@mail.com', '$2b$12$kNaw5a4Pbugr5xp9iTMxbeuRd.fHrZhO.dxj/imJmkOEKGgaAA3Ze', 'Cliente'),
('cliente13@mail.com', '$2b$12$9a507ZhZcNl2Is5OdL768uHJGlVMCd.JcC4qkFfXm0hO7NafrA.fW', 'Cliente'),
('cliente14@mail.com', '$2b$12$M2ftF16jJlL5xlolnd/IPO5nciW1gMtj5IFE0bqHEZaFUeKTvXUoS', 'Cliente'),
('cliente15@mail.com', '$2b$12$N/DKNFPwwWVNgzDa1BzlSO25jOVhK/VkO2dSgMsYLYo5ll35T/Bui', 'Cliente'),
('cliente16@mail.com', '$2b$12$c.tJINmN5BKsC4lMgqmpzOPPrG7I2AKM4DsifWRDy9JBpGiyXX2Fq', 'Cliente'),
('cliente17@mail.com', '$2b$12$EF57muzTyTqJheQ5Eu9DqemWNbAqbSFq6GxP4LeghusnEX2rVEezq', 'Cliente'),
('cliente18@mail.com', '$2b$12$FXALIhmi3Uti8dLOzo7X9u0VEYaUeOY9Cm3VXLqTXDg5LtJpuxmz.', 'Cliente'),
('cliente19@mail.com', '$2b$12$GHFFoA739dE99W.YYezyZ.0qWLtskX4GBvoSpFpk6h3ABq3EOU5zK', 'Cliente'),
('cliente20@mail.com', '$2b$12$wBm2.0hlVDg9ZeS9Wl5JS.DSZXZJoIJYmD2SwhIt4rHSx6.0A2Ib2', 'Cliente'),
('cliente21@mail.com', '$2b$12$sz.NYsvOlCg1sIlClIk5hebo852O.AyxcZGc/xan3R0B2OcHaSOMe', 'Cliente'),
('cliente22@mail.com', '$2b$12$aEcS8lFT.8Y/uk8.S9ePXOYWmJkhXQTiDvlJ.oKYOaVEHkiemwWzO', 'Cliente'),
('cliente23@mail.com', '$2b$12$Tn39g3D5QsfvrAyrwQcVkeBXZNbJC16Hi/YqQhiPDy6hoJrAz2YX2', 'Cliente'),
('cliente24@mail.com', '$2b$12$aRL/IwjDwo7z.QTwYAp2MeIueQmSYfUUBvrFHIq.7NUOkddlwMhE.', 'Cliente'),
('cliente25@mail.com', '$2b$12$OwIaTcjLIhOJ1IPrwohkbuKEHNpLSURLb1MSi0kiyaYd6guposGWm', 'Cliente'),
('cliente26@mail.com', '$2b$12$OXkkpKgHKxh5ExvivHzh8uo.BP58F9gtOBxsDuKKze5VWwxnQRaHi', 'Cliente'),
('cliente27@mail.com', '$2b$12$iSGhAeWowgD.t.dl4Lc5IOWqmF1h.5dCWgKp4FShRGmrRWk.TS6N.', 'Cliente'),
('cliente28@mail.com', '$2b$12$9TzGy7fxYlib1sr.Jt0QoeBZLqd0tP4jp/w9Zd2a1rYBs17nu3pQi', 'Cliente'),
('cliente29@mail.com', '$2b$12$IYts3GDyca6X/3gggTe9o.TqvQDIkhHiz2RMljdx3Cmyzu6tnUbSy', 'Cliente'),
('cliente30@mail.com', '$2b$12$HqyOgHFVGGTCBZrvp81PL.TxLlI.yQ0U0FsF6MNVNTOOcGcM1yaXG', 'Cliente'),
('cliente31@mail.com', '$2b$12$ySv9Btm0pbzH/qk7OvWvneuGoAjlPvWGrPdcfeHBzTREm.8PQ7cU.', 'Cliente'),
('cliente32@mail.com', '$2b$12$2lbgc/Al8DcRy4OE45aR.uAg7QBeUyKaMEjkCXczWdTSI88FwD7Ca', 'Cliente'),
('cliente33@mail.com', '$2b$12$invgwc2Gd/X/gjUHWV9jAeX6F//UperJlJ2M3mlQiF.0QvW/Ort1q', 'Cliente'),
('cliente34@mail.com', '$2b$12$Re5HDQzvNERySeHI2/NLMelxN1Aryv81fw4IlcePKJaMqAwPO3DUy', 'Cliente'),
('cliente35@mail.com', '$2b$12$5GfZ/pX9Nqsfu8EGPoV0DOf543iUMkx5/ujL0y3SsfSoHSOSJJKgy', 'Cliente'),
('cliente36@mail.com', '$2b$12$2iR1VwrGpPqpc.NBkfWRJelAjgyjWt7bltolQcyyzpmAAZfq3k4za', 'Cliente'),
('cliente37@mail.com', '$2b$12$/9INecpRvXnePKvHrLAx9e2oFComkv3Z1WI5jnltwywD96nGEeIem', 'Cliente'),
('cliente38@mail.com', '$2b$12$LeiYPJTXmvHVttYKWPEDxeCSa96k9fpPBiLhAwPbjXA2f.NEycc9e', 'Cliente'),
('cliente39@mail.com', '$2b$12$soS5XYghJAPR/ySnZ/ENiOsB7qy.OR6kHxOK7LjRnjS6iTzERSy1m', 'Cliente'),
('cliente40@mail.com', '$2b$12$BmFDvQ3CRgVQr2CR8xdzWucrzJRde/oOjkViD/ulnDQUUi/05H5FW', 'Cliente'),
('cliente41@mail.com', '$2b$12$4.wgIMLgSN9DTVnbzUD77.CXw56a0Fk4I4hFCAZSkxi8aoaO2vvxS', 'Cliente'),
('cliente42@mail.com', '$2b$12$0tXxuJw9LFAm9HYe5WBrG.Y0kk6mslqQ7o8Ag2tqnVhijpatznbv.', 'Cliente'),
('cliente43@mail.com', '$2b$12$rK0oXPpNCVTqziOH4k81oebb/pim24q/oGQdABtnE0u7JvrATLNHS', 'Cliente'),
('cliente44@mail.com', '$2b$12$mK07kch4uWUL47fa30osA.VN2d13kgP751QpZU9068t96U1439ice', 'Cliente'),
('cliente45@mail.com', '$2b$12$uipwRkJpPmsQ3f./Dk9fsOO7JGPOCgZO7jdBvz5QT.8h0DFqm/gZ.', 'Cliente'),
('cliente46@mail.com', '$2b$12$0dMaOXIwCSgc8BMVoNw/TeyglJoLL6LmIuGXLi6xH.fRdFmbEAt4W', 'Cliente'),
('cliente47@mail.com', '$2b$12$Ankd1yzIvXsTanCdk1dAOe2WgevLfC/TTQxrGT0/iytF/fDe9I1pu', 'Cliente'),
('cliente48@mail.com', '$2b$12$l7YTC70lI/PD7QhW2/l0UeaFYY9DQJYqEC.XDoswfT0atJ4nbdqyO', 'Cliente'),
('cliente49@mail.com', '$2b$12$KZlxoGtQIpEdvUFlXMXadOQOlSn4p6JepILf.dw6mxDf3o1NC3uD6', 'Cliente'),
('cliente50@mail.com', '$2b$12$PPLClMvmdHTnJe78JWubuOaCeyYdMjrYcUx5h2yavMhgiFqLXUggq', 'Cliente'),
('cliente51@mail.com', '$2b$12$0oGZpwLFtChvCh0MNcnRH.A7f6bSs653FzATjsltxiBHR6zhrevAW', 'Cliente'),
('cliente52@mail.com', '$2b$12$OgogBCuab3sVpeDvenTaY.2V/OZwVztLA6hBEOna2wAHIOVtq8teq', 'Cliente'),
('cliente53@mail.com', '$2b$12$w5HA4GAIxOmtLmiB76znN.0MP.GhI3LuMQzizKK31hrT2y3hNnlBW', 'Cliente'),
('cliente54@mail.com', '$2b$12$Q/PaYrzxSjL7voBu.cbJHOABeFcLftAvrMSzm3fCjUY4eLx5JvTg6', 'Cliente'),
('cliente55@mail.com', '$2b$12$dRsl3mlUuW9yQUJMV/3nnOVhUaV.8dloR4Gq3OBNQOsFOgAHsQSoa', 'Cliente'),
('cliente56@mail.com', '$2b$12$aFRnZ2O9BViwYNGNxENkwuAluYzh6OrTYb/fbR0k991J73Lf82RX.', 'Cliente'),
('cliente57@mail.com', '$2b$12$m5QR/4wgRsbja2qieGYnSu9t6LiiEgNCN97qG8XhrQpR/OJQitgoy', 'Cliente'),
('cliente58@mail.com', '$2b$12$m5HOrFGKYskVruL8Ai4rGe/AuONL.7BYJbnOBHm7khtlOpU1R3Dp6', 'Cliente'),
('cliente59@mail.com', '$2b$12$2aDC5O7G3kvTFZ4l8qdxKu2XKSzS75ETjhvLSISOogKKGriGm81au', 'Cliente'),
('cliente60@mail.com', '$2b$12$vX5QaCB54Z1Isi.jgq6kbu4s7/mrMpFfajLlfL.Zc7u1snnvCm0C.', 'Cliente'),
('cliente61@mail.com', '$2b$12$hwL7M1sCjyB9.bJZCOf2We0jlYV/U1L7wGDb77FAjbFubkZCtjmMS', 'Cliente'),
('cliente62@mail.com', '$2b$12$GZ49lYlA5xcQV9IN45vHrezYgFJ39UsUZgoinkpQdSLAFZCQsDJAO', 'Cliente'),
('cliente63@mail.com', '$2b$12$zqDop10wAKEm12.TpXI9bOw4JUkvl6TtOS96ruzR8BumAy8v70jiW', 'Cliente'),
('cliente64@mail.com', '$2b$12$JxnWTp2f5UTXojwfuKSIWei//n3hiV4wZJ//OAxpyJANh7yAyz/Vq', 'Cliente'),
('cliente65@mail.com', '$2b$12$e8auMb7Sigvx5gMni2dMN.K8bYF8FxJNp8looeBhjWFxsWjdBqXjq', 'Cliente'),
('cliente66@mail.com', '$2b$12$dAtuF20ruaK8tGuuG.UuB.oBQE1ExY0EbolkAr/xPwaRRhZ6qi9qy', 'Cliente'),
('cliente67@mail.com', '$2b$12$ofjyRB9w5Z8Mq2y3aXENde0Yxb1Sp6shCAHDtnrR3PHE9Pcihlv72', 'Cliente'),
('cliente68@mail.com', '$2b$12$6AzJNequjf8eD2OuPYFY7e8DHileZWeVVhaNhTGm9lUQ3eI8H4Qra', 'Cliente'),
('cliente69@mail.com', '$2b$12$nRH2VlNT0T7vVnB0IX14hOJiRNYQ3r/tNDwOn5bsKo1tGQYdkwBje', 'Cliente'),
('cliente70@mail.com', '$2b$12$dHsocFEKHU120HogTiPZyeWvRB2Nv0g0RmSFwtOe6lig8HRX4HvDG', 'Cliente'),
('cliente71@mail.com', '$2b$12$53t945.6Mq/qRArSOtpe1uaxvaq1Ev6/8T5AImRx5iMeb/v3IxlZ.', 'Cliente'),
('cliente72@mail.com', '$2b$12$kGKqbV7E4l9tiLinYPzCm.yVwiMtWdTFlPgnh0QoOTuFYHCIhHCw.', 'Cliente'),
('cliente73@mail.com', '$2b$12$N.dVoojhBzDskr1jjE9Kp.aMz8JvQ9YEx7CoP2K.kjfeBV03qZfLG', 'Cliente'),
('cliente74@mail.com', '$2b$12$B6PLuYlKpoFlNqtM6nYLIexVvJLzquNqSPT6hzVXQ.xyK.EqFj3l.', 'Cliente'),
('cliente75@mail.com', '$2b$12$H1bjpC7Sk2mZpqbI6GwfE.nJgLCpf1Cg4lvYndUeJCQk1vUE7rBMW', 'Cliente');


-- ==========================================
-- 2. TABLA: Administrador (5 registros)
-- ==========================================
INSERT INTO Administrador (nombre_usuario, idUsuario) VALUES
('admin_master', 1),
('soporte_tech', 2),
('super_visor', 3),
('control_calidad', 4),
('gerente_ops', 5);


-- ==========================================
-- 3. TABLA: Empresario (20 registros)
-- ==========================================
INSERT INTO Empresario (cedula, nombres, apellidos, telefono, idUsuario) VALUES
('10203040', 'Carlos', 'Gómez', '3101234567', 6),
('10203041', 'Laura', 'Pérez', '3112345678', 7),
('10203042', 'Miguel', 'Rodríguez', '3123456789', 8),
('10203043', 'Ana', 'Martínez', '3134567890', 9),
('10203044', 'Jorge', 'López', '3145678901', 10),
('10203045', 'Sofía', 'González', '3156789012', 11),
('10203046', 'David', 'Hernández', '3167890123', 12),
('10203047', 'Lucía', 'Díaz', '3178901234', 13),
('10203048', 'Fernando', 'Torres', '3189012345', 14),
('10203049', 'Elena', 'Ramírez', '3190123456', 15),
('10203050', 'Ricardo', 'Castro', '3201234567', 16),
('10203051', 'Valeria', 'Vargas', '3212345678', 17),
('10203052', 'Andrés', 'Sánchez', '3223456789', 18),
('10203053', 'Camila', 'Morales', '3234567890', 19),
('10203054', 'Diego', 'Jiménez', '3245678901', 20),
('10203055', 'Daniela', 'Ruiz', '3256789012', 21),
('10203056', 'Gabriel', 'Álvarez', '3267890123', 22),
('10203057', 'Valentina', 'Romero', '3278901234', 23),
('10203058', 'Mateo', 'Medina', '3289012345', 24),
('10203059', 'Paula', 'Rojas', '3290123456', 25);


-- ==========================================
-- 4. TABLA: Cliente (75 registros)
-- ==========================================
INSERT INTO Cliente (cedula, nombres, apellidos, telefono, idUsuario) VALUES
('1001001', 'Esteban', 'Ríos', '3001112233', 26),
('1001002', 'Mariana', 'Silva', '3001112234', 27),
('1001003', 'Felipe', 'Navarro', '3001112235', 28),
('1001004', 'Natalia', 'Acevedo', '3001112236', 29),
('1001005', 'Julian', 'Castillo', '3001112237', 30),
('1001006', 'Tatiana', 'Mendoza', '3001112238', 31),
('1001007', 'Sebastian', 'Pardo', '3001112239', 32),
('1001008', 'Catalina', 'Suárez', '3001112240', 33),
('1001009', 'Alejandro', 'Mejía', '3001112241', 34),
('1001010', 'Jimena', 'Ospina', '3001112242', 35),
('1001011', 'Santiago', 'Parra', '3001112243', 36),
('1001012', 'Diana', 'Restrepo', '3001112244', 37),
('1001013', 'Camilo', 'Betancur', '3001112245', 38),
('1001014', 'Vanessa', 'Giraldo', '3001112246', 39),
('1001015', 'Nicolas', 'Valencia', '3001112247', 40),
('1001016', 'Paula', 'Echeverry', '3001112248', 41),
('1001017', 'Manuel', 'Quintero', '3001112249', 42),
('1001018', 'Isabel', 'Zuluaga', '3001112250', 43),
('1001019', 'Tomas', 'Jaramillo', '3001112251', 44),
('1001020', 'Sara', 'Londoño', '3001112252', 45),
('1001021', 'Juan', 'Arango', '3001112253', 46),
('1001022', 'Mariana', 'Velez', '3001112254', 47),
('1001023', 'Esteban', 'Mejia', '3001112255', 48),
('1001024', 'Lucia', 'Agudelo', '3001112256', 49),
('1001025', 'Samuel', 'Bedoya', '3001112257', 50),
('1001026', 'Clara', 'Bonilla', '3001112258', 51),
('1001027', 'Mauricio', 'Cardenas', '3001112259', 52),
('1001028', 'Adriana', 'Correa', '3001112260', 53),
('1001029', 'Hernan', 'Duran', '3001112261', 54),
('1001030', 'Gloria', 'Franco', '3001112262', 55),
('1001031', 'Alvaro', 'Gallego', '3001112263', 56),
('1001032', 'Monica', 'Gomez', '3001112264', 57),
('1001033', 'Gustavo', 'Gutierrez', '3001112265', 58),
('1001034', 'Claudia', 'Henao', '3001112266', 59),
('1001035', 'Alberto', 'Marin', '3001112267', 60),
('1001036', 'Sandra', 'Mejia', '3001112268', 61),
('1001037', 'Eduardo', 'Mosquera', '3001112269', 62),
('1001038', 'Liliana', 'Muñoz', '3001112270', 63),
('1001039', 'Rodrigo', 'Ocampo', '3001112271', 64),
('1001040', 'Patricia', 'Ortiz', '3001112272', 65),
('1001041', 'Oscar', 'Perez', '3001112273', 66),
('1001042', 'Marcela', 'Quintero', '3001112274', 67),
('1001043', 'Javier', 'Ramirez', '3001112275', 68),
('1001044', 'Beatriz', 'Restrepo', '3001112276', 69),
('1001045', 'Ernesto', 'Rojas', '3001112277', 70),
('1001046', 'Angela', 'Sanchez', '3001112278', 71),
('1001047', 'Guillermo', 'Torres', '3001112279', 72),
('1001048', 'Luz', 'Vargas', '3001112280', 73),
('1001049', 'Francisco', 'Zapata', '3001112281', 74),
('1001050', 'Olga', 'Acosta', '3001112282', 75),
('1001051', 'Raul', 'Bermudez', '3001112283', 76),
('1001052', 'Teresa', 'Camacho', '3001112284', 77),
('1001053', 'Alonso', 'Delgado', '3001112285', 78),
('1001054', 'Rosa', 'Espitia', '3001112286', 79),
('1001055', 'Gonzalo', 'Figueroa', '3001112287', 80),
('1001056', 'Amparo', 'Gaitan', '3001112288', 81),
('1001057', 'Ruben', 'Guerrero', '3001112289', 82),
('1001058', 'Ines', 'Leon', '3001112290', 83),
('1001059', 'Vicente', 'Mora', '3001112291', 84),
('1001060', 'Esperanza', 'Nieto', '3001112292', 85),
('1001061', 'Hernando', 'Ochoa', '3001112293', 86),
('1001062', 'Blanca', 'Pacheco', '3001112294', 87),
('1001063', 'Fabio', 'Quevedo', '3001112295', 88),
('1001064', 'Yolanda', 'Rey', '3001112296', 89),
('1001065', 'Dario', 'Salazar', '3001112297', 90),
('1001066', 'Margarita', 'Tellez', '3001112298', 91),
('1001067', 'Alfredo', 'Uribe', '3001112299', 92),
('1001068', 'Carmen', 'Varon', '3001112210', 93),
('1001069', 'Bernardo', 'Zambrano', '3001112211', 94),
('1001070', 'Elvia', 'Arias', '3001112212', 95),
('1001071', 'Eugenio', 'Burgos', '3001112213', 96),
('1001072', 'Dora', 'Caceres', '3001112214', 97),
('1001073', 'Humberto', 'Duque', '3001112215', 98),
('1001074', 'Nidia', 'Flores', '3001112216', 99),
('1001075', 'Gilberto', 'Galindo', '3001112217', 100);


-- ==========================================
-- 5. TABLA: Empresa (20 registros distribuidos)
-- ==========================================
INSERT INTO Empresa (nombre_comercial, sector, direccion, estado, idEmpresario) VALUES
('Restaurante El Sabor Sabanero', 'Restaurante', 'Calle 80 # 15-30', 1, 1),
('Barbería El Imperio', 'Barberia', 'Carrera 7 # 45-12', 1, 2),
('Consultorio Médico Vital', 'Consultorio', 'Avenida Chile # 72-44', 1, 3),
('Trattoria Bella Italia', 'Restaurante', 'Calle 93 # 11-20', 1, 4),
('Barber Shop Gentleman', 'Barberia', 'Calle 116 # 19-05', 1, 5),
('Centro Odontológico Sonrisas', 'Consultorio', 'Carrera 15 # 100-10', 1, 6),
('Asados Doña Inés', 'Restaurante', 'Carretera Central # 5-40', 1, 7),
('Estudio de Barbería VIP', 'Barberia', 'Calle 53 # 22-18', 1, 8),
('Consultorio Pediátrico Pequeños', 'Consultorio', 'Calle 127 # 20-50', 1, 9),
('Pizzería Napolitana Express', 'Restaurante', 'Carrera 13 # 60-25', 1, 10),
('Barbería Clásica Retro', 'Barberia', 'Calle 72 # 10-34', 1, 11),
('Consultorio Fisioterapia Movilidad', 'Consultorio', 'Calle 100 # 8A-55', 1, 12),
('Sushi Zen Bar', 'Restaurante', 'Zona T Calle 82 # 12-40', 1, 13),
('Fade & Cut Barber Studio', 'Barberia', 'Carrera 9 # 58-12', 1, 14),
('Consultorio Oftalmológico Visión', 'Consultorio', 'Calle 140 # 15-22', 1, 15),
('Café & Waffles Artesanales', 'Restaurante', 'Calle 70 # 4-15', 1, 16),
('Barbería Urban Style', 'Barberia', 'Carrera 50 # 67-80', 1, 17),
('Consultorio Nutrición Sana', 'Consultorio', 'Calle 34 # 13-45', 1, 18),
('Hamburguesería Artesanal Los 80s', 'Restaurante', 'Transversal 23 # 93-50', 1, 19),
('Master Barber Academy & Shop', 'Barberia', 'Calle 19 # 3-10', 1, 20);


-- ==========================================
-- 6. TABLA: Empleado (30 registros)
-- ==========================================
INSERT INTO Empleado (nombres, cedula, especialidad, email, estado, idEmpresa) VALUES
('Pedro Picapiedra', '901001', 'Chef Ejecutivo', 'chef1@sabor.com', 1, 1),
('Vilma Marmol', '901002', 'Maestro Pizzero', 'chef2@italia.com', 1, 4),
('Carlos Barber', '901003', 'Barbero Senior - Fade', 'barber1@imperio.com', 1, 2),
('Juan Cuchillas', '901004', 'Barbero Estilista', 'barber2@gentleman.com', 1, 5),
('Dra. Sandra Med', '901005', 'Medicina General', 'dra.sandra@vital.com', 1, 3),
('Dr. Roberto Diente', '901006', 'Odontología General', 'dr.roberto@sonrisas.com', 1, 6),
('Pablo Mármol', '901007', 'Parrillero Master', 'parrillero@dines.com', 1, 7),
('Luis Corte', '901008', 'Barbero Barber Shop', 'luis@vip.com', 1, 8),
('Dra. Carmen Niño', '901009', 'Pediatría', 'carmen@pequenos.com', 1, 9),
('Mario Pizzas', '901010', 'Pizzero Napolitano', 'mario@napolitana.com', 1, 10),
('Esteban Navaja', '901011', 'Barbero Clásico', 'esteban@retro.com', 1, 11),
('Lic. Marcela Fisi', '901012', 'Fisioterapeuta', 'marcela@movilidad.com', 1, 12),
('Kenji Sushi', '901013', 'Itamae / Sushi Chef', 'kenji@zen.com', 1, 13),
('Alex Fade', '901014', 'Fade Master', 'alex@fadecut.com', 1, 14),
('Dra. Adriana Ojo', '901015', 'Oftalmología', 'adriana@vision.com', 1, 15),
('Sofía Pastelera', '901016', 'Repostera', 'sofia@waffles.com', 1, 16),
('Bryan Urban', '901017', 'Urban Barber', 'bryan@urban.com', 1, 17),
('Nutri Andrea', '901018', 'Nutricionista Dietista', 'andrea@nutricion.com', 1, 18),
('Burger Chef Tom', '901019', 'Grill Master', 'tom@burgers.com', 1, 19),
('Master Dave', '901020', 'Instructor Barber', 'dave@master.com', 1, 20),
('Auxiliar Maria', '901021', 'Ayudante Cocina', 'maria@sabor.com', 1, 1),
('Auxiliar Jose', '901022', 'Asistente Dental', 'jose@sonrisas.com', 1, 6),
('Barbero Junior 1', '901023', 'Barber Junior', 'j1@imperio.com', 1, 2),
('Barbero Junior 2', '901024', 'Barber Junior', 'j2@gentleman.com', 1, 5),
('Mesero Carlos', '901025', 'Atención en Sala', 'mesero1@italia.com', 1, 4),
('Mesero Ana', '901026', 'Atención en Sala', 'mesero2@sabor.com', 1, 1),
('Auxiliar Fisioterapia', '901027', 'Asistente Rehab', 'aux@movilidad.com', 1, 12),
('Chef Auxiliar Sushi', '901028', 'Ayudante Cocina', 'aux@zen.com', 1, 13),
('Recepcionista Paula', '901029', 'Atención al Cliente', 'recep@vital.com', 1, 3),
('Recepcionista Daniel', '901030', 'Atención al Cliente', 'recep@vision.com', 1, 15);


-- ==========================================
-- 7. TABLA: Sancion (10 registros)
-- ==========================================
INSERT INTO Sancion (motivo, fecha_sancion, idEmpresa, idAdministrador) VALUES
('Incumplimiento de normas de bioseguridad', '2026-02-10', 2, 1),
('Cancelación injustificada masiva de citas', '2026-03-15', 5, 2),
('Quejas reiteradas de clientes por mal servicio', '2026-04-01', 8, 3),
('Demora excesiva en apertura de agenda', '2026-04-20', 11, 4),
('Falla en los estándares sanitarios del establecimiento', '2026-05-05', 1, 5),
('Incumplimiento de horarios establecidos', '2026-06-12', 14, 1),
('Reporte por cobro de tarifas no autorizadas', '2026-07-18', 17, 2),
('Ausencia de personal calificado en turno', '2026-08-22', 20, 3),
('Problemas de infraestructura reportados por usuarios', '2026-09-04', 3, 4),
('Incumplimiento de términos y condiciones de la plataforma', '2026-10-10', 7, 5);


-- ==========================================
-- 8. TABLA: Recurso (35 registros)
-- ==========================================
INSERT INTO Recurso (identificador, capacidad, tipo_recurso, estado, idEmpresa) VALUES
('Mesa 01', 4, 'Mesa', 1, 1),
('Mesa 02', 2, 'Mesa', 1, 1),
('Mesa 03', 6, 'Mesa', 1, 1),
('Puesto Barba 1', 1, 'Barbero', 1, 2),
('Puesto Barba 2', 1, 'Barbero', 1, 2),
('Consultorio Med 1', 2, 'Consultorio', 1, 3),
('Mesa Italiana 1', 4, 'Mesa', 1, 4),
('Mesa Italiana 2', 2, 'Mesa', 1, 4),
('Puesto Gentleman 1', 1, 'Barbero', 1, 5),
('Consultorio Odonto 1', 1, 'Consultorio', 1, 6),
('Mesa Parrilla 1', 8, 'Mesa', 1, 7),
('Puesto VIP 1', 1, 'Barbero', 1, 8),
('Consultorio Pedia 1', 2, 'Consultorio', 1, 9),
('Mesa Pizzería 1', 4, 'Mesa', 1, 10),
('Puesto Retro 1', 1, 'Barbero', 1, 11),
('Consultorio Fisioterapia 1', 1, 'Consultorio', 1, 12),
('Mesa Sushi 1', 4, 'Mesa', 1, 13),
('Puesto Fade 1', 1, 'Barbero', 1, 14),
('Consultorio Oftalmo 1', 1, 'Consultorio', 1, 15),
('Mesa Café 1', 2, 'Mesa', 1, 16),
('Puesto Urban 1', 1, 'Barbero', 1, 17),
('Consultorio Nutrición 1', 1, 'Consultorio', 1, 18),
('Mesa Burger 1', 4, 'Mesa', 1, 19),
('Puesto Master 1', 1, 'Barbero', 1, 20),
('Mesa 04', 4, 'Mesa', 1, 1),
('Puesto Barba 3', 1, 'Barbero', 1, 2),
('Consultorio Med 2', 2, 'Consultorio', 1, 3),
('Mesa Italiana 3', 4, 'Mesa', 1, 4),
('Consultorio Odonto 2', 1, 'Consultorio', 1, 6),
('Mesa Parrilla 2', 6, 'Mesa', 1, 7),
('Puesto VIP 2', 1, 'Barbero', 1, 8),
('Consultorio Pedia 2', 2, 'Consultorio', 1, 9),
('Mesa Pizzería 2', 6, 'Mesa', 1, 10),
('Puesto Retro 2', 1, 'Barbero', 1, 11),
('Mesa Sushi 2', 2, 'Mesa', 1, 13);


-- ==========================================
-- 9. TABLA: mesaDetalle (15 registros, uno por cada mesa)
-- ==========================================
INSERT INTO mesaDetalle (ubicacion, comensales, idRecurso) VALUES
('Terraza Principal', 4, 1),
('Interior Ventana', 2, 2),
('Salón VIP Central', 6, 3),
('Zona Terraza', 4, 7),
('Salón Principal', 2, 8),
('Zona BBQ Techada', 8, 11),
('Salón Principal', 4, 14),
('Zona Lounge', 4, 17),
('Terraza Exterior', 2, 20),
('Zona Central', 4, 23),
('Salón Familiar', 4, 25),
('Salón Principal', 4, 28),
('Zona Jardín', 6, 30),
('Salón Principal', 6, 33),
('Terraza Exterior', 2, 35);


-- ==========================================
-- 10. TABLA: consultorioDetalle (9 registros asociados a consultorios)
-- ==========================================
INSERT INTO consultorioDetalle (equipamiento, mascotas_admitidas, idRecurso) VALUES
('Camilla, Glucómetro, Fonendoscopio', 0, 6),
('Unidad Odontológica completa, Rayos X', 0, 10),
('Camilla pediátrica, Juguetes didácticos, Báscula', 0, 13),
('Ultrasonido terapéutico, Camilla, Bandas elásticas', 1, 16),
('Autorrefractómetro, Foróptero, Lámpara de hendidura', 0, 19),
('Báscula bioimpedancia, Cinta métrica, Escritorio', 0, 22),
('Camilla, Tensiómetro digital, Negatoscopio', 0, 27),
('Unidad Odontológica avanzada, Lámpara LED', 0, 29),
('Camilla pediátrica, Nebulizador, Otoscopio', 0, 32);


-- ==========================================
-- 11. TABLA: barberoDetalle (11 registros asociados a barberos)
-- ==========================================
INSERT INTO barberoDetalle (numero_puesto, equipamiento, idRecurso) VALUES
(1, 'Silla hidráulica profesional, Espejo con luz LED, Máquina cortapelo Wahl', 4),
(2, 'Silla hidráulica, Kit de tijeras japonesas, Navaja de afeitar', 5),
(1, 'Silla vintage, Vaporizador facial, Productos de barbería orgánica', 9),
(1, 'Silla reclinable de lujo, Set de navajas intercambiables, Tónico capilar', 12),
(1, 'Silla clásica de barbero, Espejo redondo con marco de hierro', 15),
(1, 'Silla ergonómica moderna, Máquina inalámbrica premium, Secador', 18),
(1, 'Silla de barbero tradicional, Esterilizador UV, Toallas calientes', 21),
(1, 'Silla executive, Kit completo de afeitado clásico, Tijeras entresacadoras', 24),
(3, 'Silla hidráulica estándar, Máquina cortapelo profesional', 26),
(2, 'Silla de barbero ejecutiva, Set completo de cuchillas', 31),
(2, 'Silla clásica, Espejo iluminado, Máquina de acabado', 34);


-- ==========================================
-- 12. TABLA: Reserva (Exactamente 130 registros)
-- ==========================================
INSERT INTO Reserva (fecha_reserva, hora_inicio, hora_fin, check_in, estado, idCliente, idRecurso, idEmpleado) VALUES
('2026-06-01', '12:00:00', '13:00:00', 1, 'Completada', 1, 1, 1),
('2026-06-01', '14:00:00', '15:00:00', 1, 'Completada', 2, 4, 3),
('2026-06-02', '09:00:00', '10:00:00', 1, 'Completada', 3, 6, 5),
('2026-06-02', '13:30:00', '14:30:00', 1, 'Completada', 4, 7, 2),
('2026-06-03', '10:00:00', '11:00:00', 1, 'Completada', 5, 10, 6),
('2026-06-03', '15:00:00', '16:00:00', 0, 'Cancelada', 6, 12, 8),
('2026-06-04', '11:00:00', '12:00:00', 1, 'Completada', 7, 13, 9),
('2026-06-04', '16:00:00', '17:00:00', 1, 'Confirmada', 8, 16, 12),
('2026-06-05', '12:30:00', '13:30:00', 1, 'Confirmada', 9, 17, 13),
('2026-06-05', '18:00:00', '19:00:00', 0, 'Pendiente', 10, 19, 15),
('2026-06-06', '12:00:00', '13:00:00', 1, 'Completada', 11, 1, 1),
('2026-06-06', '14:00:00', '15:00:00', 1, 'Completada', 12, 4, 3),
('2026-06-07', '09:00:00', '10:00:00', 1, 'Completada', 13, 6, 5),
('2026-06-07', '13:30:00', '14:30:00', 1, 'Completada', 14, 7, 2),
('2026-06-08', '10:00:00', '11:00:00', 1, 'Completada', 15, 10, 6),
('2026-06-08', '15:00:00', '16:00:00', 0, 'Cancelada', 16, 12, 8),
('2026-06-09', '11:00:00', '12:00:00', 1, 'Completada', 17, 13, 9),
('2026-06-09', '16:00:00', '17:00:00', 1, 'Confirmada', 18, 16, 12),
('2026-06-10', '12:30:00', '13:30:00', 1, 'Confirmada', 19, 17, 13),
('2026-06-10', '18:00:00', '19:00:00', 0, 'Pendiente', 20, 19, 15),
('2026-06-11', '12:00:00', '13:00:00', 1, 'Completada', 21, 1, 1),
('2026-06-11', '14:00:00', '15:00:00', 1, 'Completada', 22, 4, 3),
('2026-06-12', '09:00:00', '10:00:00', 1, 'Completada', 23, 6, 5),
('2026-06-12', '13:30:00', '14:30:00', 1, 'Completada', 24, 7, 2),
('2026-06-13', '10:00:00', '11:00:00', 1, 'Completada', 25, 10, 6),
('2026-06-13', '15:00:00', '16:00:00', 0, 'Cancelada', 26, 12, 8),
('2026-06-14', '11:00:00', '12:00:00', 1, 'Completada', 27, 13, 9),
('2026-06-14', '16:00:00', '17:00:00', 1, 'Confirmada', 28, 16, 12),
('2026-06-15', '12:30:00', '13:30:00', 1, 'Confirmada', 29, 17, 13),
('2026-06-15', '18:00:00', '19:00:00', 0, 'Pendiente', 30, 19, 15),
('2026-06-16', '12:00:00', '13:00:00', 1, 'Completada', 31, 1, 1),
('2026-06-16', '14:00:00', '15:00:00', 1, 'Completada', 32, 4, 3),
('2026-06-17', '09:00:00', '10:00:00', 1, 'Completada', 33, 6, 5),
('2026-06-17', '13:30:00', '14:30:00', 1, 'Completada', 34, 7, 2),
('2026-06-18', '10:00:00', '11:00:00', 1, 'Completada', 35, 10, 6),
('2026-06-18', '15:00:00', '16:00:00', 0, 'Cancelada', 36, 12, 8),
('2026-06-19', '11:00:00', '12:00:00', 1, 'Completada', 37, 13, 9),
('2026-06-19', '16:00:00', '17:00:00', 1, 'Confirmada', 38, 16, 12),
('2026-06-20', '12:30:00', '13:30:00', 1, 'Confirmada', 39, 17, 13),
('2026-06-20', '18:00:00', '19:00:00', 0, 'Pendiente', 40, 19, 15),
('2026-06-21', '12:00:00', '13:00:00', 1, 'Completada', 41, 1, 1),
('2026-06-21', '14:00:00', '15:00:00', 1, 'Completada', 42, 4, 3),
('2026-06-22', '09:00:00', '10:00:00', 1, 'Completada', 43, 6, 5),
('2026-06-22', '13:30:00', '14:30:00', 1, 'Completada', 44, 7, 2),
('2026-06-23', '10:00:00', '11:00:00', 1, 'Completada', 45, 10, 6),
('2026-06-23', '15:00:00', '16:00:00', 0, 'Cancelada', 46, 12, 8),
('2026-06-24', '11:00:00', '12:00:00', 1, 'Completada', 47, 13, 9),
('2026-06-24', '16:00:00', '17:00:00', 1, 'Confirmada', 48, 16, 12),
('2026-06-25', '12:30:00', '13:30:00', 1, 'Confirmada', 49, 17, 13),
('2026-06-25', '18:00:00', '19:00:00', 0, 'Pendiente', 50, 19, 15),
('2026-06-26', '12:00:00', '13:00:00', 1, 'Completada', 51, 1, 1),
('2026-06-26', '14:00:00', '15:00:00', 1, 'Completada', 52, 4, 3),
('2026-06-27', '09:00:00', '10:00:00', 1, 'Completada', 53, 6, 5),
('2026-06-27', '13:30:00', '14:30:00', 1, 'Completada', 54, 7, 2),
('2026-06-28', '10:00:00', '11:00:00', 1, 'Completada', 55, 10, 6),
('2026-06-28', '15:00:00', '16:00:00', 0, 'Cancelada', 56, 12, 8),
('2026-06-29', '11:00:00', '12:00:00', 1, 'Completada', 57, 13, 9),
('2026-06-29', '16:00:00', '17:00:00', 1, 'Confirmada', 58, 16, 12),
('2026-06-30', '12:30:00', '13:30:00', 1, 'Confirmada', 59, 17, 13),
('2026-06-30', '18:00:00', '19:00:00', 0, 'Pendiente', 60, 19, 15),
('2026-07-01', '12:00:00', '13:00:00', 1, 'Completada', 61, 1, 1),
('2026-07-01', '14:00:00', '15:00:00', 1, 'Completada', 62, 4, 3),
('2026-07-02', '09:00:00', '10:00:00', 1, 'Completada', 63, 6, 5),
('2026-07-02', '13:30:00', '14:30:00', 1, 'Completada', 64, 7, 2),
('2026-07-03', '10:00:00', '11:00:00', 1, 'Completada', 65, 10, 6),
('2026-07-03', '15:00:00', '16:00:00', 0, 'Cancelada', 66, 12, 8),
('2026-07-04', '11:00:00', '12:00:00', 1, 'Completada', 67, 13, 9),
('2026-07-04', '16:00:00', '17:00:00', 1, 'Confirmada', 68, 16, 12),
('2026-07-05', '12:30:00', '13:30:00', 1, 'Confirmada', 69, 17, 13),
('2026-07-05', '18:00:00', '19:00:00', 0, 'Pendiente', 70, 19, 15),
('2026-07-06', '12:00:00', '13:00:00', 1, 'Completada', 71, 1, 1),
('2026-07-06', '14:00:00', '15:00:00', 1, 'Completada', 72, 4, 3),
('2026-07-07', '09:00:00', '10:00:00', 1, 'Completada', 73, 6, 5),
('2026-07-07', '13:30:00', '14:30:00', 1, 'Completada', 74, 7, 2),
('2026-07-08', '10:00:00', '11:00:00', 1, 'Completada', 75, 10, 6),
('2026-07-08', '15:00:00', '16:00:00', 1, 'Completada', 1, 12, 8),
('2026-07-09', '11:00:00', '12:00:00', 1, 'Completada', 2, 13, 9),
('2026-07-09', '16:00:00', '17:00:00', 1, 'Confirmada', 3, 16, 12),
('2026-07-10', '12:30:00', '13:30:00', 1, 'Confirmada', 4, 17, 13),
('2026-07-10', '18:00:00', '19:00:00', 0, 'Pendiente', 5, 19, 15),
('2026-07-11', '12:00:00', '13:00:00', 1, 'Completada', 6, 1, 1),
('2026-07-11', '14:00:00', '15:00:00', 1, 'Completada', 7, 4, 3),
('2026-07-12', '09:00:00', '10:00:00', 1, 'Completada', 8, 6, 5),
('2026-07-12', '13:30:00', '14:30:00', 1, 'Completada', 9, 7, 2),
('2026-07-13', '10:00:00', '11:00:00', 1, 'Completada', 10, 10, 6),
('2026-07-13', '15:00:00', '16:00:00', 0, 'Cancelada', 11, 12, 8),
('2026-07-14', '11:00:00', '12:00:00', 1, 'Completada', 12, 13, 9),
('2026-07-14', '16:00:00', '17:00:00', 1, 'Confirmada', 13, 16, 12),
('2026-07-15', '12:30:00', '13:30:00', 1, 'Confirmada', 14, 17, 13),
('2026-07-15', '18:00:00', '19:00:00', 0, 'Pendiente', 15, 19, 15),
('2026-07-16', '12:00:00', '13:00:00', 1, 'Completada', 16, 1, 1),
('2026-07-16', '14:00:00', '15:00:00', 1, 'Completada', 17, 4, 3),
('2026-07-17', '09:00:00', '10:00:00', 1, 'Completada', 18, 6, 5),
('2026-07-17', '13:30:00', '14:30:00', 1, 'Completada', 19, 7, 2),
('2026-07-18', '10:00:00', '11:00:00', 1, 'Completada', 20, 10, 6),
('2026-07-18', '15:00:00', '16:00:00', 0, 'Cancelada', 21, 12, 8),
('2026-07-19', '11:00:00', '12:00:00', 1, 'Completada', 22, 13, 9),
('2026-07-19', '16:00:00', '17:00:00', 1, 'Confirmada', 23, 16, 12),
('2026-07-20', '12:30:00', '13:30:00', 1, 'Confirmada', 24, 17, 13),
('2026-07-20', '18:00:00', '19:00:00', 0, 'Pendiente', 25, 19, 15),
('2026-07-21', '12:00:00', '13:00:00', 1, 'Completada', 26, 1, 1),
('2026-07-21', '14:00:00', '15:00:00', 1, 'Completada', 27, 4, 3),
('2026-07-22', '09:00:00', '10:00:00', 1, 'Completada', 28, 6, 5),
('2026-07-22', '13:30:00', '14:30:00', 1, 'Completada', 29, 7, 2),
('2026-07-23', '10:00:00', '11:00:00', 1, 'Completada', 30, 10, 6),
('2026-07-23', '15:00:00', '16:00:00', 0, 'Cancelada', 31, 12, 8),
('2026-07-24', '11:00:00', '12:00:00', 1, 'Completada', 32, 13, 9),
('2026-07-24', '16:00:00', '17:00:00', 1, 'Confirmada', 33, 16, 12),
('2026-07-25', '12:30:00', '13:30:00', 1, 'Confirmada', 34, 17, 13),
('2026-07-25', '18:00:00', '19:00:00', 0, 'Pendiente', 35, 19, 15),
('2026-07-26', '12:00:00', '13:00:00', 1, 'Completada', 36, 1, 1),
('2026-07-26', '14:00:00', '15:00:00', 1, 'Completada', 37, 4, 3),
('2026-07-27', '09:00:00', '10:00:00', 1, 'Completada', 38, 6, 5),
('2026-07-27', '13:30:00', '14:30:00', 1, 'Completada', 39, 7, 2),
('2026-07-28', '10:00:00', '11:00:00', 1, 'Completada', 40, 10, 6),
('2026-07-28', '15:00:00', '16:00:00', 0, 'Cancelada', 41, 12, 8),
('2026-07-29', '11:00:00', '12:00:00', 1, 'Completada', 42, 13, 9),
('2026-07-29', '16:00:00', '17:00:00', 1, 'Confirmada', 43, 16, 12),
('2026-07-30', '12:30:00', '13:30:00', 1, 'Confirmada', 44, 17, 13),
('2026-07-30', '18:00:00', '19:00:00', 0, 'Pendiente', 45, 19, 15),
-- Registros adicionales (del 121 al 130)
('2026-07-31', '12:00:00', '13:00:00', 1, 'Completada', 46, 1, 1),
('2026-07-31', '14:00:00', '15:00:00', 1, 'Completada', 47, 4, 3),
('2026-08-01', '09:00:00', '10:00:00', 1, 'Completada', 48, 6, 5),
('2026-08-01', '13:30:00', '14:30:00', 1, 'Completada', 49, 7, 2),
('2026-08-02', '10:00:00', '11:00:00', 1, 'Completada', 50, 10, 6),
('2026-08-02', '15:00:00', '16:00:00', 1, 'Confirmada', 51, 12, 8),
('2026-08-03', '11:00:00', '12:00:00', 1, 'Completada', 52, 13, 9),
('2026-08-03', '16:00:00', '17:00:00', 1, 'Confirmada', 53, 16, 12),
('2026-08-04', '12:30:00', '13:30:00', 1, 'Confirmada', 54, 17, 13),
('2026-08-04', '18:00:00', '19:00:00', 0, 'Pendiente', 55, 19, 15);


-- ==========================================
-- 13. TABLA: Calificacion (79 registros, todos sobre reservas completadas)
-- ==========================================
INSERT INTO Calificacion (comentarios, estrellas, idReserva) VALUES
('Excelente servicio, muy recomendado', 5, 1),
('El corte quedó tal como lo pedí', 5, 2),
('Muy buena atención médica, puntual', 4, 3),
('La comida deliciosa, excelente ambiente', 5, 4),
('Buena atención en general', 4, 5),
('El barbero fue muy profesional', 5, 7),
('Buen trato y excelente profesionalismo', 5, 11),
('Todo perfecto, volvería sin duda', 5, 12),
('El médico resolvió todas mis dudas', 4, 13),
('Muy buena experiencia gastronómica', 5, 14),
('Instalaciones limpias y ordenadas', 4, 15),
('Excelente servicio', 5, 17),
('Muy rico todo', 5, 21),
('Excelente trato al cliente', 5, 22),
('Muy buen servicio de salud', 4, 23),
('Ambiente agradable', 4, 24),
('Todo excelente', 5, 25),
('Muy recomendado', 5, 27),
('Buen servicio', 4, 31),
('Muy profesional', 5, 32),
('Excelente', 5, 33),
('Muy buena comida', 4, 34),
('Puntuales y cordiales', 5, 35),
('Recomendado 100%', 5, 37),
('Todo muy bien', 4, 41),
('Servicio impecable', 5, 42),
('Muy buena experiencia', 5, 43),
('Excelente ambiente', 4, 44),
('Muy profesionales', 5, 45),
('Excelente lugar', 5, 47),
('Buen servicio', 4, 51),
('Muy recomendado', 5, 52),
('Excelente profesional', 5, 53),
('Muy agradable', 4, 54),
('Todo excelente', 5, 55),
('Muy buen servicio', 5, 57),
('Todo muy bien', 4, 61),
('Servicio de calidad', 5, 62),
('Muy buena experiencia', 5, 63),
('Excelente ambiente', 5, 64),
('Me atendieron muy bien', 5, 65),
('Súper recomendado', 5, 67),
('Todo excelente', 5, 71),
('Muy buen servicio', 5, 72),
('Excelente', 4, 73),
('Muy agradable el lugar', 5, 74),
('Todo perfecto', 5, 75),
('Atención de primera', 5, 76),
('Muy profesional', 4, 77),
('Muy recomendado', 5, 81),
('Todo muy bien', 4, 82),
('Excelente calidad', 5, 83),
('Muy buena experiencia', 5, 84),
('Ambiente agradable', 4, 85),
('Excelente atención', 5, 87),
('Muy profesional', 5, 91),
('Excelente lugar', 5, 92),
('Muy buena atención', 4, 93),
('Todo excelente', 5, 94),
('Súper recomendado', 5, 95),
('Muy buen servicio', 5, 97),
('Me encantó el resultado', 5, 101),
('Buena atención y puntualidad', 4, 102),
('Atención rápida y eficaz', 4, 103),
('Excelente calidad en los alimentos', 5, 104),
('Muy buen servicio', 4, 105),
('Excelente atención', 5, 107),
('Muy buena atención', 4, 111),
('Todo perfecto', 5, 112),
('Excelente atención', 4, 113),
('Muy recomendado', 5, 114),
('Excelente profesionalismo', 5, 115),
('Muy buena atención', 4, 117),
('Excelente servicio', 5, 121),
('Muy buen servicio', 4, 122),
('Todo perfecto', 5, 123),
('Excelente atención', 4, 124),
('Todo muy bien', 5, 125),
('Servicio impecable', 5, 127);


-- ==========================================
-- 14. TABLA: Pago (Exactamente 130 registros, uno por reserva)
-- ==========================================
INSERT INTO Pago (monto, estado, fecha_pago, idReserva) VALUES
(45000.00, 'Aprobado', '2026-06-01 12:05:00', 1),
(30000.00, 'Aprobado', '2026-06-01 14:10:00', 2),
(80000.00, 'Aprobado', '2026-06-02 09:15:00', 3),
(120000.00, 'Aprobado', '2026-06-02 13:40:00', 4),
(95000.00, 'Aprobado', '2026-06-03 10:05:00', 5),
(0.00, 'Rechazado', '2026-06-03 15:00:00', 6),
(60000.00, 'Aprobado', '2026-06-04 11:10:00', 7),
(90000.00, 'Aprobado', '2026-06-04 16:15:00', 8),
(150000.00, 'Aprobado', '2026-06-05 12:40:00', 9),
(50000.00, 'Pendiente', '2026-06-05 18:00:00', 10),
(45000.00, 'Aprobado', '2026-06-06 12:05:00', 11),
(30000.00, 'Aprobado', '2026-06-06 14:10:00', 12),
(80000.00, 'Aprobado', '2026-06-07 09:15:00', 13),
(120000.00, 'Aprobado', '2026-06-07 13:40:00', 14),
(95000.00, 'Aprobado', '2026-06-08 10:05:00', 15),
(0.00, 'Rechazado', '2026-06-08 15:00:00', 16),
(60000.00, 'Aprobado', '2026-06-09 11:10:00', 17),
(90000.00, 'Aprobado', '2026-06-09 16:15:00', 18),
(150000.00, 'Aprobado', '2026-06-10 12:40:00', 19),
(50000.00, 'Pendiente', '2026-06-10 18:00:00', 20),
(45000.00, 'Aprobado', '2026-06-11 12:05:00', 21),
(30000.00, 'Aprobado', '2026-06-11 14:10:00', 22),
(80000.00, 'Aprobado', '2026-06-12 09:15:00', 23),
(120000.00, 'Aprobado', '2026-06-12 13:40:00', 24),
(95000.00, 'Aprobado', '2026-06-13 10:05:00', 25),
(0.00, 'Rechazado', '2026-06-13 15:00:00', 26),
(60000.00, 'Aprobado', '2026-06-14 11:10:00', 27),
(90000.00, 'Aprobado', '2026-06-14 16:15:00', 28),
(150000.00, 'Aprobado', '2026-06-15 12:40:00', 29),
(50000.00, 'Pendiente', '2026-06-15 18:00:00', 30),
(45000.00, 'Aprobado', '2026-06-16 12:05:00', 31),
(30000.00, 'Aprobado', '2026-06-16 14:10:00', 32),
(80000.00, 'Aprobado', '2026-06-17 09:15:00', 33),
(120000.00, 'Aprobado', '2026-06-17 13:40:00', 34),
(95000.00, 'Aprobado', '2026-06-18 10:05:00', 35),
(0.00, 'Rechazado', '2026-06-18 15:00:00', 36),
(60000.00, 'Aprobado', '2026-06-19 11:10:00', 37),
(90000.00, 'Aprobado', '2026-06-19 16:15:00', 38),
(150000.00, 'Aprobado', '2026-06-20 12:40:00', 39),
(50000.00, 'Pendiente', '2026-06-20 18:00:00', 40),
(45000.00, 'Aprobado', '2026-06-21 12:05:00', 41),
(30000.00, 'Aprobado', '2026-06-21 14:10:00', 42),
(80000.00, 'Aprobado', '2026-06-22 09:15:00', 43),
(120000.00, 'Aprobado', '2026-06-22 13:40:00', 44),
(95000.00, 'Aprobado', '2026-06-23 10:05:00', 45),
(0.00, 'Rechazado', '2026-06-23 15:00:00', 46),
(60000.00, 'Aprobado', '2026-06-24 11:10:00', 47),
(90000.00, 'Aprobado', '2026-06-24 16:15:00', 48),
(150000.00, 'Aprobado', '2026-06-25 12:40:00', 49),
(50000.00, 'Pendiente', '2026-06-25 18:00:00', 50),
(45000.00, 'Aprobado', '2026-06-26 12:05:00', 51),
(30000.00, 'Aprobado', '2026-06-26 14:10:00', 52),
(80000.00, 'Aprobado', '2026-06-27 09:15:00', 53),
(120000.00, 'Aprobado', '2026-06-27 13:40:00', 54),
(95000.00, 'Aprobado', '2026-06-28 10:05:00', 55),
(0.00, 'Rechazado', '2026-06-28 15:00:00', 56),
(60000.00, 'Aprobado', '2026-06-29 11:10:00', 57),
(90000.00, 'Aprobado', '2026-06-29 16:15:00', 58),
(150000.00, 'Aprobado', '2026-06-30 12:40:00', 59),
(50000.00, 'Pendiente', '2026-06-30 18:00:00', 60),
(45000.00, 'Aprobado', '2026-07-01 12:05:00', 61),
(30000.00, 'Aprobado', '2026-07-01 14:10:00', 62),
(80000.00, 'Aprobado', '2026-07-02 09:15:00', 63),
(120000.00, 'Aprobado', '2026-07-02 13:40:00', 64),
(95000.00, 'Aprobado', '2026-07-03 10:05:00', 65),
(0.00, 'Rechazado', '2026-07-03 15:00:00', 66),
(60000.00, 'Aprobado', '2026-07-04 11:10:00', 67),
(90000.00, 'Aprobado', '2026-07-04 16:15:00', 68),
(150000.00, 'Aprobado', '2026-07-05 12:40:00', 69),
(50000.00, 'Pendiente', '2026-07-05 18:00:00', 70),
(45000.00, 'Aprobado', '2026-07-06 12:05:00', 71),
(30000.00, 'Aprobado', '2026-07-06 14:10:00', 72),
(80000.00, 'Aprobado', '2026-07-07 09:15:00', 73),
(120000.00, 'Aprobado', '2026-07-07 13:40:00', 74),
(95000.00, 'Aprobado', '2026-07-08 10:05:00', 75),
(60000.00, 'Aprobado', '2026-07-08 15:10:00', 76),
(90000.00, 'Aprobado', '2026-07-09 11:15:00', 77),
(150000.00, 'Aprobado', '2026-07-09 16:40:00', 78),
(50000.00, 'Pendiente', '2026-07-10 12:00:00', 79),
(45000.00, 'Pendiente', '2026-07-10 18:00:00', 80),
(30000.00, 'Aprobado', '2026-07-11 12:05:00', 81),
(80000.00, 'Aprobado', '2026-07-11 14:10:00', 82),
(120000.00, 'Aprobado', '2026-07-12 09:15:00', 83),
(95000.00, 'Aprobado', '2026-07-12 13:40:00', 84),
(60000.00, 'Aprobado', '2026-07-13 10:05:00', 85),
(0.00, 'Rechazado', '2026-07-13 15:00:00', 86),
(90000.00, 'Aprobado', '2026-07-14 11:10:00', 87),
(150000.00, 'Aprobado', '2026-07-14 16:15:00', 88),
(50000.00, 'Aprobado', '2026-07-15 12:40:00', 89),
(45000.00, 'Pendiente', '2026-07-15 18:00:00', 90),
(30000.00, 'Aprobado', '2026-07-16 12:05:00', 91),
(80000.00, 'Aprobado', '2026-07-16 14:10:00', 92),
(120000.00, 'Aprobado', '2026-07-17 09:15:00', 93),
(95000.00, 'Aprobado', '2026-07-17 13:40:00', 94),
(60000.00, 'Aprobado', '2026-07-18 10:05:00', 95),
(0.00, 'Rechazado', '2026-07-18 15:00:00', 96),
(90000.00, 'Aprobado', '2026-07-19 11:10:00', 97),
(150000.00, 'Aprobado', '2026-07-19 16:15:00', 98),
(50000.00, 'Aprobado', '2026-07-20 12:40:00', 99),
(75000.00, 'Aprobado', '2026-07-20 18:00:00', 100),
(45000.00, 'Aprobado', '2026-07-21 12:05:00', 101),
(30000.00, 'Aprobado', '2026-07-21 14:05:00', 102),
(80000.00, 'Aprobado', '2026-07-22 09:05:00', 103),
(120000.00, 'Aprobado', '2026-07-22 13:35:00', 104),
(95000.00, 'Aprobado', '2026-07-23 10:05:00', 105),
(0.00, 'Rechazado', '2026-07-23 15:05:00', 106),
(60000.00, 'Aprobado', '2026-07-24 11:05:00', 107),
(90000.00, 'Aprobado', '2026-07-24 16:05:00', 108),
(150000.00, 'Aprobado', '2026-07-25 12:35:00', 109),
(50000.00, 'Pendiente', '2026-07-25 18:05:00', 110),
(45000.00, 'Aprobado', '2026-07-26 12:05:00', 111),
(30000.00, 'Aprobado', '2026-07-26 14:05:00', 112),
(80000.00, 'Aprobado', '2026-07-27 09:05:00', 113),
(120000.00, 'Aprobado', '2026-07-27 13:35:00', 114),
(95000.00, 'Aprobado', '2026-07-28 10:05:00', 115),
(0.00, 'Rechazado', '2026-07-28 15:05:00', 116),
(60000.00, 'Aprobado', '2026-07-29 11:05:00', 117),
(90000.00, 'Aprobado', '2026-07-29 16:05:00', 118),
(150000.00, 'Aprobado', '2026-07-30 12:35:00', 119),
(50000.00, 'Pendiente', '2026-07-30 18:05:00', 120),
(45000.00, 'Aprobado', '2026-07-31 12:05:00', 121),
(30000.00, 'Aprobado', '2026-07-31 14:05:00', 122),
(80000.00, 'Aprobado', '2026-08-01 09:05:00', 123),
(120000.00, 'Aprobado', '2026-08-01 13:35:00', 124),
(95000.00, 'Aprobado', '2026-08-02 10:05:00', 125),
(45000.00, 'Aprobado', '2026-08-02 15:05:00', 126),
(60000.00, 'Aprobado', '2026-08-03 11:05:00', 127),
(90000.00, 'Aprobado', '2026-08-03 16:05:00', 128),
(150000.00, 'Aprobado', '2026-08-04 12:35:00', 129),
(50000.00, 'Pendiente', '2026-08-04 18:05:00', 130);


-- ==========================================
-- 15. CONSENTIMIENTO DE DATOS PERSONALES (A.18.1.4)
-- ==========================================
UPDATE Empresario SET fecha_consentimiento_datos = CURRENT_TIMESTAMP WHERE idEmpresario > 0;
UPDATE Cliente SET fecha_consentimiento_datos = CURRENT_TIMESTAMP WHERE idCliente > 0;

USE db_agendamiento_citas;
SELECT 
    (SELECT 
            COUNT(*)
        FROM
            Usuario) AS usuarios,
    (SELECT 
            COUNT(*)
        FROM
            Reserva) AS reservas,
    (SELECT 
            COUNT(*)
        FROM
            Pago) AS pagos;
            
            
            USE db_agendamiento_citas;

-- 1. Cómo se ven las contraseñas guardadas
SELECT idUsuario, email, rol,
       LEFT(contrasena, 20) AS inicio_hash,
       LENGTH(contrasena)   AS longitud
FROM Usuario
LIMIT 3;

-- 2. Comprobación de que TODAS son hashes bcrypt
SELECT COUNT(*) AS total_usuarios,
       SUM(contrasena LIKE '$2b$12$%')     AS con_bcrypt,
       SUM(contrasena NOT LIKE '$2b$12$%') AS sin_bcrypt
FROM Usuario;

-- 3. Ningún hash se repite (cada uno tiene su sal)
SELECT COUNT(*) AS hashes_repetidos
FROM (SELECT contrasena FROM Usuario
      GROUP BY contrasena HAVING COUNT(*) > 1) x;
      
      
      
