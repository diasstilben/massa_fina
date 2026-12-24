import pygame 
from pygame.locals import *
from sys import exit 
from random import randint 

pygame.init()

largura = 640
altura = 480
x = 0
y = 0 

bloco_largura = 40
bloco_altura = 50

contador = 0
velocidade = 3
fonte = pygame.font.SysFont("Arial", 36)

alvo = pygame.Rect(300, 200, 30, 30)

img_jogador = pygame.image.load("imagens/jogador.png")
img_alvo = pygame.image.load("imagens/alvo.png")
img_fundo = pygame.image.load("imagens/fundo.png")
img_turbo = pygame.image.load("imagens/jogador_turbo.png")

tela = pygame.display.set_mode((largura,altura))

pygame.display.set_caption('Jogo')

relogio = pygame.time.Clock()


def ler_direcao(teclas):
    dx = 0
    dy = 0
    if teclas[K_a]:
        dx -= 1 
    if teclas[K_w]:
        dy -= 1
    if teclas[K_d]:
        dx += 1
    if teclas[K_s]:
        dy += 1
    if dy != 0 and dx != 0:
        dx = dx * 0.7 
        dy = dy * 0.7
    return dx,dy

while True:

    
    img_rotacionada = img_jogador

    for event in pygame.event.get():
        if event.type == QUIT:
            pygame.quit()
            exit()
    
    teclas = pygame.key.get_pressed()

    dx,dy = ler_direcao(teclas)
    x += dx * velocidade
    y += dy * velocidade

    

    if x < 0: 
        x = 0
    if x > largura - bloco_largura: 
        x = largura - bloco_largura
    if y < 0:
        y = 0
    if y > altura - bloco_altura:
        y = altura - bloco_altura
    
    jogador = pygame.Rect(x, y, bloco_largura, bloco_altura)
    if jogador.colliderect(alvo):
        contador = contador + 1
        alvo.x = randint(0,largura - 30)
        alvo.y = randint(0,altura - 30)

    relogio.tick(100)
    tela.blit(img_fundo, (0,0))
    texto = fonte.render(str(contador), True, (255,255,255))
    tela.blit(texto, (600,1))
    tela.blit(img_rotacionada, (x, y))
    tela.blit(img_alvo, (alvo.x , alvo.y))
    
    pygame.display.update()
